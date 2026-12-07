# nix-darwin

Shared by Mooings-MacBook-Pro and Mooings-MacBook-Air: both import their modules
and the sops file from here. `<host>` below is either name.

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

Enable Remote Login (SSH) to generate host keys for sops-nix:

```console
sudo systemsetup -setremotelogin on
```

SSH from another machine to trigger host key generation:

```console
ssh <host>.local
```

Back on this machine, turn Remote Login off again:

```console
sudo systemsetup -setremotelogin off
```

Finally:

```console
sudo nix --extra-experimental-features nix-command --extra-experimental-features \
  flakes run nix-darwin -- switch  --flake ".#<host>"
sudo mv /etc/nix/nix.conf /etc/nix/nix.conf.before-nix-darwin
sudo mv /etc/zshenv /etc/zshenv.before-nix-darwin
```

## Secrets (sops)

Own file, shared by both hosts. Each host key (age) decrypts for nix-darwin,
each user SSH key (age) for home-manager (`home/sops.nix`), GPG key edits. Not a
recipient of `secrets/default.yaml`.

GPG key (first host only; import it on the other host instead):

```console
gpg --full-generate-key
gpg --list-secret-keys --keyid-format long   # copy the fingerprint
```

Import on the other host:

```console
nix run nixpkgs#gnupg -- --import <key.asc>
```

Host key:

```console
nix shell nixpkgs#ssh-to-age -c ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub
```

User key (home-manager):

```console
nix shell nixpkgs#ssh-to-age -c ssh-to-age < ~/.ssh/id_ed25519.pub
```

Add the keys to the Mooing rule in `.sops.yaml` (above the generic rule), then
re-encrypt:

```console
sops updatekeys machines/.mooing/secrets/default.yaml
```

Create or edit:

```console
sops machines/.mooing/secrets/default.yaml
```

## Homebrew Package Management

The list lives in `machines/.mooing/brew-list.nix`. Both laptops install it with
the `tools` CLI (`machines/.mooing/home/brew.nix`) on a regular Homebrew
install, not nix-darwin `homebrew` or nix-homebrew.
