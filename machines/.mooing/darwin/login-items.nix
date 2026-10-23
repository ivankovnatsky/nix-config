{
  config,
  lib,
  pkgs,
  ...
}:

let
  homeDir = config.users.users.${config.system.primaryUser}.home;
in
{
  # After home-manager activation, so copyApps has placed NextDNS.app.
  system.activationScripts.postActivation.text = lib.mkAfter ''
    ${pkgs.settingsctl}/bin/settings login set "Amethyst,Bitwarden,Hammerspoon,Mac Mouse Fix,${homeDir}/Applications/Home Manager Apps/NextDNS.app" || true
  '';
}
