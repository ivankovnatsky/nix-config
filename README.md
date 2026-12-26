# nix-config

A declarative Nix Flake managing Linux (via `NixOS`) hosts alongside user
environments configured with `home-manager`.

## Structure

```
flake.nix              Flake inputs and configuration entry points
flake/                 Flake helpers and system configuration builders
machines/<hostname>/   Host-specific system and home-manager configurations
modules/               Custom and reusable modules for NixOS and Home Manager
home/                  Modular home-manager profiles and application configurations
overlays/              Nixpkgs overlays
secrets/               Encrypted secrets managed with sops-nix
```

## Repo setup

```console
# Create the GitHub repo
gh repo create ivankovnatsky/nix-config --public --disable-wiki

# Push main
git push -u origin main

# Or switch an existing private repo
gh repo edit ivankovnatsky/nix-config --visibility public \
  --accept-visibility-change-consequences
```

## GitHub Actions

```console
gh api -X PUT repos/ivankovnatsky/nix-config/actions/permissions -F \
  enabled=true -f allowed_actions=all
```
