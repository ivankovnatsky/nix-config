{ config, pkgs, ... }:

let
  muxyDir = "${config.home.homeDirectory}/Library/Application Support/Muxy 2";

  # Terminal font, same as kitty (home/kitty). Muxy's font settings write here.
  ghosttyConf = pkgs.writeText "muxy-ghostty.conf" ''
    font-family = ${config.flags.fontGeneral}
    font-size = 13
    # kitty: adjust_line_height 110%
    adjust-cell-height = 10%
  '';
in
{
  local.tools.settings.files = [
    {
      source = "${./settings.toml}";
      target = "${muxyDir}/settings.toml";
      mode = "0644";
    }
    {
      source = "${ghosttyConf}";
      target = "${muxyDir}/ghostty.conf";
      mode = "0644";
    }
  ];
}
