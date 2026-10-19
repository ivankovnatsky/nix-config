{ config, pkgs, ... }:

let
  # Macterm loads this file after the Ghostty config; keys here win.
  # Terminal font, same as kitty (home/kitty) and muxy (home/muxy).
  ghosttyConf = pkgs.writeText "macterm-config.ghostty" ''
    font-family = ${config.flags.fontGeneral}
    font-size = 13
    # kitty: adjust_line_height 110%
    adjust-cell-height = 10%
    # Themes: kitty dark (home/kitty, muxy dark_theme) and GitHub Light
    theme = dark:Kitty Default,light:GitHub Light Default
  '';
in
{
  # Macterm forces background-opacity from its own setting (default 0.8);
  # Ghostty config can't override it. 1 = solid background.
  targets.darwin.defaults."com.thdxg.macterm"."macterm.window.opacity" = 1.0;

  local.tools.settings.files = [
    {
      source = "${ghosttyConf}";
      target = "${config.home.homeDirectory}/.config/macterm/config.ghostty";
      mode = "0644";
    }
  ];
}
