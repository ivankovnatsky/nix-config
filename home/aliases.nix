{
  config,
  lib,
  pkgs,
}:

let
  inherit (pkgs.stdenv.targetPlatform) isDarwin isLinux;
  inherit (config.flags) preferHomebrew;

  syncthingHomeDir =
    if isDarwin then "~/Library/Application\\ Support/Syncthing" else "~/.config/syncthing";

  commonShellAliases = {
    # TODO: add function nix-prefetch-url $url | xargs nix hash to-sri --type sha256
    g = if preferHomebrew then "git" else "${pkgs.git}/bin/git";
    erd = "${
      if preferHomebrew then "erd" else "${pkgs.erdtree}/bin/erd"
    } --color auto --human -L 1 --layout inverted --icons --long --hidden";
    # Let's not use GNU Coreutils mkdir for now.
    mkdir = "mkdir -p";
    less = "less -RS";
    syncthing = "${
      if config.flags.packagesFromTools then "syncthing" else "${pkgs.syncthing}/bin/syncthing"
    } serve --no-browser";
    stc = "${pkgs.stc-cli}/bin/stc -homedir ${syncthingHomeDir}";
    codex = "codex --sandbox danger-full-access";
    agy = "agy --dangerously-skip-permissions";
    c = "claude";
    claude = "claude --chrome";
  };

in
if config.flags.purpose == "home" then
  commonShellAliases
  // {
    wl-copy = lib.mkIf isLinux "${pkgs.wl-clipboard}/bin/wl-copy -n";
  }
else
  commonShellAliases
  // {
    # We use pulumi in mise CLI.
    p = "pulumi";
    k = if preferHomebrew then "kubectl" else "${pkgs.kubectl}/bin/kubectl";
    argocd = "argocd --grpc-web";
  }
