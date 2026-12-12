# Mooings-MacBook-Air

The one-time manual steps for a fresh laptop (Claude Code, Terminal permissions,
logins, GPG signing, GitHub and GHE access, aws-sso, k8s-context, Bitwarden
CLIs) are kept in private notes.

Install nix using the Determinate Systems GUI installer (`.pkg`):

<https://determinate.systems/install/>

```console
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
```

Log in to the Bitwarden account to fetch the GitHub token, then clone the repo:

```console
git clone https://x-access-token:<TOKEN>@github.com/ivankovnatsky/nix-config ~/Sources/github.com/ivankovnatsky/nix-config
```

Check instructions here:

<https://github.com/nix-darwin/nix-darwin>

Install rosetta:

```console
softwareupdate --install-rosetta
```

Finally:

```console
sudo nix --extra-experimental-features nix-command --extra-experimental-features \
  flakes run nix-darwin -- switch  --flake ".#Mooings-MacBook-Air"
sudo mv /etc/nix/nix.conf /etc/nix/nix.conf.before-nix-darwin
sudo mv /etc/zshenv /etc/zshenv.before-nix-darwin
```

## Secrets (sops)

The Air's secrets live in the tools-config repo (`secrets/mooing.yaml`),
rendered by `tools` with the user SSH key.

## Homebrew Package Management

The list lives in the tools-config repo. The laptop installs it with the
standalone `tools` CLI on a regular Homebrew install, not nix-darwin `homebrew`
or nix-homebrew.
