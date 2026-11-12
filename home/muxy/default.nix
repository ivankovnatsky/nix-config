{ config, pkgs, ... }:

let
  muxyDir = "${config.home.homeDirectory}/Library/Application Support/Muxy 2";

  # Terminal font, same as kitty (home/kitty).
  # Muxy 2.2+ reads terminal.toml; its old ghostty.conf is only imported once.
  # @FONT@ is the only templated value; the rest is what Muxy wrote.
  terminalToml = pkgs.writeText "muxy-terminal.toml" (
    builtins.replaceStrings [ "@FONT@" ] [ config.flags.fontGeneral ] (
      builtins.readFile ./terminal.toml
    )
  );
in
{
  local.tools.settings.files = [
    # Options: https://github.com/muxy-app/muxy/blob/5fed660e506e842bce6e5a47ed90ddc12811ffe3/crates/muxy-app-core/src/settings/appearance.rs
    # Settings docs: https://github.com/muxy-app/muxy/blob/main/docs/user-guide/settings.md
    # tab_focused_focus: false = All Projects, true = Focus Current Project
    # Muxy rewrites it (recent lists): overwrite, no .tools backup.
    {
      source = "${./settings.toml}";
      target = "${muxyDir}/settings.toml";
      mode = "0644";
      backup = false;
    }
    {
      source = "${terminalToml}";
      target = "${muxyDir}/terminal.toml";
      mode = "0644";
    }
  ];
}
