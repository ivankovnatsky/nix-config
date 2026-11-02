{ pkgs, ... }:

{
  # Only enables apps already listed under Accessibility. Add new ones once
  # (needs authentication): settings accessibility enable "NAME" --add-missing
  system.activationScripts.postActivation.text = ''
    ${pkgs.settingsctl}/bin/settings accessibility set "Amethyst,bash,Hammerspoon,kitty,Mac Mouse Fix Helper,Muxy,Terminal"
  '';
}
