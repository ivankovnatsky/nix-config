{
  config,
  pkgs,
  lib,
  ...
}:

let
  storage = config.flags.externalStoragePath;
  mkArr = import ./arr.nix { inherit config pkgs lib; };
in
{
  local.launchd.services.sonarr = mkArr {
    name = "sonarr";
    package = pkgs.sonarr;
    binary = "Sonarr";
    apiKeySecret = "arr-sonarr-api-key";
    extraDirs = [
      "${storage}/Media/TV"
      "${storage}/Media/Downloads/TV-Sonarr"
    ];
  };
}
