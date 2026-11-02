{ config, ... }:

{
  local.hammerspoon.sysstats.extraDisks = [
    {
      # Nerd Font md-database (Lua escape).
      icon = "\\u{F01BC}";
      path = dirOf config.flags.externalStoragePath;
    }
  ];
}
