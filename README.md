# nix-config

My [NixOS](https://nixos.org) setup, described in one Nix flake: the system itself
and everything in my home folder, through
[Home Manager](https://github.com/nix-community/home-manager).

It runs one machine, `a3`, a desktop that is also a home server. My Macs are set up with
[tools](https://github.com/ivankovnatsky/tools) and
[tools-config](https://github.com/ivankovnatsky/tools-config) instead.

Feel free to copy ideas. It won't run on your machine as is, because the secrets and
the hardware are mine.

## Use it

On the machine, from a checkout of this repo:

```console
make test-build   # check what would be built, change nothing
make              # build and switch to the new system
```

`make` runs `git add -A` first, because a flake only sees files git knows about.

## Where things are

| Path | What is in it |
| --- | --- |
| `machines/<hostname>/` | What one machine uses: `nixos/` for the system, `home/` for the user |
| `home/` | Shared settings for programs such as git, fish and kitty |
| `system/` | Shared system settings |
| `modules/` | Options of my own that machines can turn on |
| `overlays/` | Packages I changed |
| `templates/` | Config files with placeholders for private values |
| `secrets/` | Secrets, encrypted with [sops-nix](https://github.com/Mic92/sops-nix) |
| `flake/` | Puts the machines together |

To change something, start in `machines/<hostname>/` and follow its imports.

## Repo setup

For creating the repo again from scratch:

```console
gh repo create ivankovnatsky/nix-config --public --disable-wiki
git push -u origin main
gh api -X PUT repos/ivankovnatsky/nix-config/actions/permissions \
  -F enabled=true -f allowed_actions=all
```

To make an existing private repo public:

```console
gh repo edit ivankovnatsky/nix-config --visibility public \
  --accept-visibility-change-consequences
```

## License

[MIT](LICENSE.md)
