# nix-darwin

Shared by Mooings-MacBook-Pro and Mooings-MacBook-Air: both import their modules
and the sops file from here. `<host>` below is either name.

Install claude code CLI:
<https://code.claude.com/docs/en/quickstart#native-install-recommended>

Log in to the Claude account (probably already logged in).

Install nix using the Determinate Systems GUI installer (`.pkg`):

<https://determinate.systems/install/>

```console
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
```

Log in to the Bitwarden account to fetch the GitHub token, then clone the repo:

```console
git clone https://x-access-token:<TOKEN>@github.com/ivankovnatsky/nix-config ~/Sources/github.com/ivankovnatsky/nix-config
```

Install Developer tools, they still needed for brew to work normally, run any
git command for that.

Grant Terminal Full Disk Access: System Settings → Privacy & Security → Full
Disk Access → enable Terminal.

Grant Terminal Accessibility: System Settings → Privacy & Security → Device
Control and Data Access → enable Terminal.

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

## Git signing

`home/git.nix`: Mooing identity by default, main GitHub identity under
`~/Sources/github.com/ivankovnatsky/`. The Mooing name and email live in sops
(`darwin/git-identity.nix`).

Both identities sign with the same GPG key, which needs both emails as uids:

```console
gpg --quick-add-uid 5662DFA75DBE66B9 "Ivan Kovnatsky <75213+ivankovnatsky@users.noreply.github.com>"
gpg --check-trustdb   # new uid shows [unknown] until the trustdb is rebuilt
gpg -K 5662DFA75DBE66B9   # uid should show [ultimate]
# export only the GitHub uid, so the other email isn't published
gpg --armor --export-options export-minimal \
  --export-filter keep-uid="mbox=75213+ivankovnatsky@users.noreply.github.com" \
  --export 5662DFA75DBE66B9 | pbcopy
```

Paste into GitHub → Settings → SSH and GPG keys → New GPG key.

For GHE, export only the Mooing uid (email read from the sops-rendered
identity):

```console
gpg --armor --export-options export-minimal \
  --export-filter keep-uid="mbox=$(git config -f /run/secrets/rendered/git-identity user.email)" \
  --export 5662DFA75DBE66B9 | pbcopy
```

Paste into GHE → Settings → SSH and GPG keys → New GPG key.

## GitHub push access (nix-config, tools, tools-config)

A fine-grained token scoped to these repos, instead of an account SSH key or
`gh auth login` via browser (both grant access to every repo).

1. Open the prefilled form (personal account):
   <https://github.com/settings/personal-access-tokens/new?name=mooing-nix-config&target_name=ivankovnatsky&expires_in=none&contents=write&pull_requests=write>
2. Repository access → Only select repositories → `ivankovnatsky/nix-config`,
   `ivankovnatsky/tools`, `ivankovnatsky/tools-config` (can't be prefilled)
3. Generate token and copy it (shown once)

```console
pbpaste | gh auth login --hostname github.com --with-token   # token copied in step 3
gh auth status
git push
```

`gh` stores it in the Keychain; git already uses `gh auth git-credential` for
`https://github.com`.

To add a repo to an existing token: GitHub → Settings → Developer settings →
Fine-grained tokens → `mooing-nix-config` → Edit → Repository access → add the
repo → Update. The token value stays the same; no re-login needed.

## GHE login

`<gh.host>` is in sops (`gh.host`):

```console
gh auth login --hostname <gh.host> --git-protocol https --web
ghorg clone fortress
```

Org admin API (org Actions, secrets, rulesets, webhooks, packages, network
configurations) needs extra scopes:

```console
gh auth refresh --hostname <gh.host> --scopes admin:org,admin:org_hook,read:packages,read:network_configurations
```

## aws-sso

```console
aws-sso login
aws-sso setup profiles --force   # writes ~/.aws/config profiles
```

For several accounts at once, turn on multi-session support in the AWS console
(account menu → Turn on multi-session support).

## k8s-context

Needs the aws-sso profiles above. Writes one kubeconfig per EKS cluster to
`~/.kube.<account>.<cluster>/config`:

```console
k8s-context generate           # --prune also removes configs for gone clusters
```

## rbw

```console
rbw login
```

## Homebrew Package Management

### Update Workflow

1. Update homebrew flakes to get latest package definitions:

   ```console
   make flake-update-homebrew
   ```

## General

- Login
  - Bitwarden
  - Teams
  - WhatsApp
  - Firefox
    - Bitwarden extension
    - Sync
  - pi:
- See Notes config settings for other settings

## TODO

- Consider moving some items to Obsidian notes
