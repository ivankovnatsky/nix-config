{
  config,
  pkgs,
  lib,
  ...
}:

let
  mkArr = import ./arr.nix { inherit config pkgs lib; };
in
{
  local.launchd.services.prowlarr = mkArr {
    name = "prowlarr";
    package = pkgs.prowlarr;
    binary = "Prowlarr";
    apiKeySecret = "arr-prowlarr-api-key";
    # Indexer definitions need cultures beyond invariant.
    environment.DOTNET_SYSTEM_GLOBALIZATION_PREDEFINED_CULTURES_ONLY = "false";
  };
}
