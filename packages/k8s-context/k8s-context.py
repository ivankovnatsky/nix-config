#!/usr/bin/env python3
"""
Kubernetes context switcher with one isolated kubeconfig per cluster.

Each cluster lives in its own ~/.kube.<account>.<short-name>/config, so a
shell only ever sees the single cluster its KUBECONFIG points at. The account
name keeps similar cluster names apart across accounts.

Under fish shell:
    eval (k8s-context)                     # interactive mode
    eval (k8s-context account.short-name)  # direct mode
    k8s-context generate                   # write configs for all declared clusters
    k8s-context generate --prune           # also remove generated configs no longer declared

Clusters file (default ~/.config/k8s-context/clusters, override with
K8S_CONTEXT_CLUSTERS), one EKS cluster per line, '#' starts a comment:

    <aws-profile> <region> <eks-cluster-name> [short-name]

<short-name> defaults to the EKS cluster name. <account> is resolved from the
profile's account ID: the aws-sso account name when aws-sso knows it,
otherwise the account ID itself. Both parts are lowercased.
"""

import csv
import os
import re
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from functools import cache
from pathlib import Path

import click

HOME = Path.home()
KUBE_DIR_PREFIX = ".kube."
CLUSTERS_LINE_FORMAT = "<aws-profile> <region> <eks-cluster-name> [short-name]"
# Each part of the ~/.kube.<account>.<short-name> path; no dots, so the
# account and short name stay unambiguous
NAME_PART_RE = re.compile(r"^[a-z0-9_-]+$")


@dataclass(frozen=True)
class Cluster:
    profile: str
    region: str
    name: str
    short_name: str


def log(msg: str) -> None:
    """Print message to stderr, keeping stdout eval-able."""
    click.echo(msg, err=True)


def fail(msg: str) -> None:
    log(f"Error: {msg}")
    sys.exit(1)


def kube_dir(name: str) -> Path:
    return HOME / f"{KUBE_DIR_PREFIX}{name}"


def clusters_file() -> Path:
    if path := os.environ.get("K8S_CONTEXT_CLUSTERS"):
        return Path(path)
    config_home = os.environ.get("XDG_CONFIG_HOME") or HOME / ".config"
    return Path(config_home) / "k8s-context" / "clusters"


def existing_clusters() -> list[str]:
    """Find all config names with a ~/.kube.<name>/config file."""
    return sorted(
        path.name.removeprefix(KUBE_DIR_PREFIX)
        for path in HOME.glob(f"{KUBE_DIR_PREFIX}*")
        if (path / "config").is_file()
    )


def to_name_part(value: str) -> str:
    """Lowercase and replace anything outside [a-z0-9_-] with '-'."""
    return re.sub(r"[^a-z0-9_-]+", "-", value.lower()).strip("-")


def parse_clusters(path: Path) -> list[Cluster]:
    """Parse and validate the whole clusters file before anything is written."""
    if not path.is_file():
        fail(f"Clusters file '{path}' not found")

    clusters: list[Cluster] = []
    for line_no, line in enumerate(path.read_text().splitlines(), start=1):
        fields = line.split("#", 1)[0].split()
        if not fields:
            continue
        where = f"{path}:{line_no}"
        if len(fields) not in (3, 4):
            fail(f"{where}: expected '{CLUSTERS_LINE_FORMAT}'")
        profile, region, name = fields[:3]
        short_name = (fields[3] if len(fields) == 4 else name).lower()
        if not NAME_PART_RE.match(short_name):
            fail(
                f"{where}: short name '{short_name}' may only contain "
                "letters, digits, '_' and '-'"
            )
        clusters.append(Cluster(profile, region, name, short_name))

    if not clusters:
        fail(f"No clusters declared in '{path}'")
    return clusters


@cache
def aws_sso_account_names() -> dict[str, str]:
    """Map account ID to its aws-sso name, empty when aws-sso is unavailable."""
    if not shutil.which("aws-sso"):
        return {}
    result = subprocess.run(
        ["aws-sso", "list", "--csv", "AccountId", "AccountName", "AccountAlias"],
        capture_output=True,
        text=True,
    )
    if result.returncode != 0:
        return {}
    names = {}
    for row in csv.reader(result.stdout.splitlines()):
        if len(row) != 3:
            continue
        account_id, configured_name, sso_name = row
        # AccountName is the user's local override, AccountAlias the SSO name
        if name := configured_name or sso_name:
            names[account_id.zfill(12)] = name
    return names


@cache
def account_name(profile: str) -> str | None:
    """Resolve a profile to a stable account name, None if it can't be resolved."""
    result = subprocess.run(
        [
            "aws",
            "sts",
            "get-caller-identity",
            "--profile",
            profile,
            "--query",
            "Account",
            "--output",
            "text",
        ],
        stdout=subprocess.PIPE,
        text=True,
    )
    account_id = result.stdout.strip()
    if result.returncode != 0 or not account_id:
        return None
    return to_name_part(aws_sso_account_names().get(account_id, account_id)) or None


def is_generated(config_name: str) -> bool:
    """Whether ~/.kube.<config-name> holds only a config written by generate.

    generate sets the context to the directory name and authenticates with
    'aws eks get-token', so hand-made configs and directories with anything
    besides the config file are never treated as generated.
    """
    target_dir = kube_dir(config_name)
    config = target_dir / "config"
    if target_dir.is_symlink() or config.is_symlink():
        return False
    if [entry.name for entry in target_dir.iterdir()] != ["config"]:
        return False
    lines = {line.strip() for line in config.read_text().splitlines()}
    return {
        f"current-context: {config_name}",
        "command: aws",
        "- eks",
        "- get-token",
    } <= lines


def write_config(cluster: Cluster, config_name: str) -> bool:
    """Write a fresh kubeconfig to a temp dir, then swap it in atomically.

    Nothing under ~/.kube.<config-name> is created or changed if aws fails.
    """
    target_dir = kube_dir(config_name)

    # Never let aws pick up or modify a config from the environment
    env = {k: v for k, v in os.environ.items() if k != "KUBECONFIG"}
    # Temp dir in HOME keeps the final rename on the same filesystem
    with tempfile.TemporaryDirectory(prefix=".k8s-context-generate.", dir=HOME) as tmp:
        tmp_config = Path(tmp) / "config"
        result = subprocess.run(
            [
                "aws",
                "eks",
                "update-kubeconfig",
                "--kubeconfig",
                str(tmp_config),
                "--profile",
                cluster.profile,
                "--region",
                cluster.region,
                "--name",
                cluster.name,
                "--alias",
                config_name,
            ],
            env=env,
            stdout=subprocess.DEVNULL,
        )
        if result.returncode != 0 or not tmp_config.is_file():
            return False
        tmp_config.chmod(0o600)
        target_dir.mkdir(mode=0o700, exist_ok=True)
        target_dir.chmod(0o700)
        tmp_config.replace(target_dir / "config")
    return True


class DefaultGroup(click.Group):
    """Route anything that isn't a subcommand to the default 'use' command."""

    def parse_args(self, ctx, args):
        if not args or (args[0] not in self.commands and not args[0].startswith("-")):
            args = ["use", *args]
        return super().parse_args(ctx, args)


@click.group(cls=DefaultGroup)
def cli():
    """Switch between isolated per-cluster kubeconfigs."""


@cli.command(hidden=True)
@click.argument("cluster_name", required=False)
def use(cluster_name):
    """Print the KUBECONFIG export for a cluster (fzf when no name given)."""
    configs = existing_clusters()
    if not configs:
        fail("No Kubernetes configs found in ~/.kube.*/ directories")

    if cluster_name:
        if cluster_name not in configs:
            fail(f"Cluster '{cluster_name}' not found")
        selected = cluster_name
    else:
        if not shutil.which("fzf"):
            fail("fzf is not installed")
        result = subprocess.run(
            [
                "fzf",
                "--height",
                "40%",
                "--border",
                "--prompt=Select Kubernetes Cluster > ",
            ],
            input="\n".join(configs),
            stdout=subprocess.PIPE,
            text=True,
        )
        selected = result.stdout.strip()

    if selected:
        click.echo(f"export KUBECONFIG='{kube_dir(selected) / 'config'}'")


@cli.command()
@click.option(
    "--prune",
    is_flag=True,
    help="Remove generated configs of clusters no longer declared.",
)
def generate(prune):
    """Write ~/.kube.<account>.<short-name>/config for every declared cluster.

    Only ever writes those files: never touches ~/.kube/config and keeps the
    existing file on failure. Undeclared configs are left untouched unless
    --prune is given, and even then only ones generate wrote are removed, and
    only when every declared cluster succeeded.
    """
    clusters = parse_clusters(clusters_file())
    if not shutil.which("aws"):
        fail("aws is not installed")

    # Resolve every name before writing anything, so duplicates abort the run
    failed = False
    named: dict[str, Cluster] = {}
    for cluster in clusters:
        account = account_name(cluster.profile)
        if account is None:
            log(
                f"failed  {cluster.name} (cannot resolve account for profile '{cluster.profile}')"
            )
            failed = True
            continue
        config_name = f"{account}.{cluster.short_name}"
        if config_name in named:
            fail(
                f"duplicate cluster '{config_name}' ({named[config_name].name} and {cluster.name})"
            )
        named[config_name] = cluster

    for config_name, cluster in named.items():
        if write_config(cluster, config_name):
            log(f"ok      {config_name} -> {kube_dir(config_name) / 'config'}")
        else:
            log(f"failed  {config_name} (existing config left unchanged)")
            failed = True

    for name in existing_clusters():
        if name in named:
            continue
        if not prune:
            log(f"skipped {name} (not declared, left untouched)")
        elif failed:
            log(f"skipped {name} (not pruned, some clusters failed)")
        elif not is_generated(name):
            log(
                f"skipped {name} (not generated by k8s-context or holds other files, left untouched)"
            )
        else:
            (kube_dir(name) / "config").unlink()
            kube_dir(name).rmdir()
            log(f"pruned  {name}")

    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    cli(prog_name="k8s-context")
