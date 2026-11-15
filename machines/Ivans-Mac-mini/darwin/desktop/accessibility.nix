{ pkgs, ... }:

{
  system.activationScripts.postActivation.text = ''
    ${pkgs.settingsctl}/bin/settings accessibility set "Amethyst,Hammerspoon,Mac Mouse Fix Helper,Muxy,Terminal,kitty"
  '';
}
