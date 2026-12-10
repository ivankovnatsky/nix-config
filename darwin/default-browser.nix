{ config, pkgs, ... }:

{
  system.activationScripts.postActivation.text = ''
    ${pkgs.defaultbrowser}/bin/defaultbrowser ${config.flags.defaultBrowser}
  '';
}
