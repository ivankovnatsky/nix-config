{ pkgs, ... }:

{
  system = {
    activationScripts.postActivation.text = ''
      ${pkgs.settingsctl}/bin/settings appearance --init
    '';
  };
}
