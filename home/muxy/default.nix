{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.local.muxy;
  muxyDir = "${config.home.homeDirectory}/Library/Application Support/Muxy 2";

  # Terminal font, same as kitty (home/kitty).
  # Muxy 2.2+ reads terminal.toml; its old ghostty.conf is only imported once.
  # @FONT@ is the only templated value; the rest is what Muxy wrote.
  terminalToml = pkgs.writeText "muxy-terminal.toml" (
    builtins.replaceStrings [ "@FONT@" ] [ config.flags.fontGeneral ] (
      builtins.readFile ./terminal.toml
    )
  );

  digits = map toString (lib.range 1 9);
  swapDigitKeys =
    builtins.replaceStrings
      (
        map (n: "select_project${n} = \"ctrl-${n}\"") digits
        ++ map (n: "select_tab${n} = \"cmd-${n}\"") digits
        ++ [
          "new_tab = \"cmd-t\""
          "paste = \"cmd-v\""
        ]
      )
      (
        map (n: "select_project${n} = \"cmd-${n}\"") digits
        ++ map (n: "select_tab${n} = \"ctrl-${n}\"") digits
        ++ [
          "new_tab = \"ctrl-shift-t\""
          "paste = \"ctrl-shift-v\""
        ]
      );

  settingsToml = pkgs.writeText "muxy-settings.toml" (
    (if cfg.cmdDigitSelectsProject then swapDigitKeys else lib.id) (builtins.readFile ./settings.toml)
  );
in
{
  options.local.muxy.cmdDigitSelectsProject = lib.mkEnableOption "cmd-N for projects, ctrl-N and ctrl-shift-t for tabs, ctrl-shift-v to paste";

  config.local.tools.settings.files = [
    # Options: https://github.com/muxy-app/muxy/blob/5fed660e506e842bce6e5a47ed90ddc12811ffe3/crates/muxy-app-core/src/settings/appearance.rs
    # Settings docs: https://github.com/muxy-app/muxy/blob/main/docs/user-guide/settings.md
    # tab_focused_focus: false = All Projects, true = Focus Current Project
    # Muxy rewrites it (recent lists): overwrite, no .tools backup.
    {
      source = "${settingsToml}";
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
