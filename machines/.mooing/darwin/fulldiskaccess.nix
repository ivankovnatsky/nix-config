{ pkgs, ... }:

{
  # Only enables apps already listed under Full Disk Access. Add new ones once
  # (needs authentication): settings fulldiskaccess --enable "NAME" --add-missing
  #
  # This drives System Settings via osascript, which is unreliable (UI
  # automation breaks across macOS releases and flakes). Consider dropping it
  # or finding a better way.
  system.activationScripts.postActivation.text = ''
    ${pkgs.settingsctl}/bin/settings fulldiskaccess --enable "kitty,Macterm,Muxy,sshd-keygen-wrapper,Terminal"
  '';
}
