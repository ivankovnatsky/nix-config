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
  local.launchd.services.radarr = mkArr {
    name = "radarr";
    package = pkgs.radarr;
    binary = "Radarr";
    apiKeySecret = "arr-radarr-api-key";
    extraDirs = [
      "${storage}/Media/Movies"
      "${storage}/Media/Downloads/Radarr"
    ];
  };
}
