{ config, pkgs, ... }:

let
  homeDir = config.users.users.${config.system.primaryUser}.home;
in
{
  system.activationScripts.postActivation.text = ''
    ${pkgs.settingsctl}/bin/settings login set "Bitwarden,Hammerspoon,${homeDir}/Applications/Home Manager Apps/NextDNS.app" || true
  '';
}
