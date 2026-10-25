{ config, lib, ... }:
{
  programs.nushell = {
    enable = true;
    loadSessionVariables = lib.versionAtLeast config.home.stateVersion "26.11";
  };
}
