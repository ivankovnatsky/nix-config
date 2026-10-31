{ config, ... }:
let
  storage = config.flags.externalStoragePath;
in
{
  local.qmd = {
    enable = true;
    cacheDir = "${storage}/.cache/qmd";
    waitForPath = storage;
    collections.notes = {
      path = "${config.home.homeDirectory}/Notes";
    };
  };
}
