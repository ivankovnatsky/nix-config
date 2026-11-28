{ config, pkgs, ... }:

let
  # ArchWiki has no git source; the official arch-wiki-docs package is
  # rebuilt from the wiki roughly monthly, so most runs stop at the version check.
  archWikiSync = pkgs.writeShellApplication {
    name = "arch-wiki-sync";
    runtimeInputs = with pkgs; [
      coreutils
      curl
      gnutar
      rsync
      zstd
    ];
    text = ''
      dest=''${1:-}
      root=/Volumes/Storage/Data/Sources
      case "$dest" in
        "$root"/?*) ;;
        *)
          echo "target must be under $root/: '$dest'" >&2
          exit 1
          ;;
      esac
      case "/$dest/" in
        */../* | */./*)
          echo "target must not contain . or .. components: $dest" >&2
          exit 1
          ;;
      esac
      url=https://archlinux.org/packages/extra/any/arch-wiki-docs/download/

      pkgUrl=$(curl -fsS --proto '=https' --proto-redir '=https' -o /dev/null -w '%{redirect_url}' "$url")
      case "$pkgUrl" in
        https://*) ;;
        *)
          echo "package redirect from $url is not https: '$pkgUrl'" >&2
          exit 1
          ;;
      esac
      pkg=''${pkgUrl##*/}
      if [ -z "$pkg" ]; then
        echo "no package name in $pkgUrl" >&2
        exit 1
      fi

      if [ -f "$dest/.version" ] && [ "$(cat "$dest/.version")" = "$pkg" ]; then
        echo "up to date: $pkg"
        exit 0
      fi

      tmp=$(mktemp -d)
      trap 'rm -rf "$tmp"' EXIT
      curl -fsSL --proto '=https' --proto-redir '=https' -o "$tmp/pkg.tar.zst" "$pkgUrl"
      tar -xf "$tmp/pkg.tar.zst" -C "$tmp" usr/share/doc/arch-wiki/html
      mkdir -p "$dest"
      rsync -a --delete --exclude .version "$tmp/usr/share/doc/arch-wiki/html/" "$dest/"
      echo "$pkg" >"$dest/.version"
      echo "updated: $pkg"
    '';
  };
in
{
  local.launchd.services.arch-wiki-sync = {
    enable = true;
    waitForPath = config.flags.externalStoragePath;
    command = "${archWikiSync}/bin/arch-wiki-sync ${config.flags.externalStoragePath}/Sources/wiki.archlinux.org";
    keepAlive = false;
    extraServiceConfig = {
      StartCalendarInterval = {
        Hour = 12;
        Minute = 0;
      };
    };
  };
}
