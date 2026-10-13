{ pkgs, ... }:

{
  # Only enables apps already listed under Full Disk Access. Add new ones once
  # (needs authentication): settings fulldiskaccess --enable "NAME" --add-missing
  system.activationScripts.postActivation.text = ''
    ${pkgs.settingsctl}/bin/settings fulldiskaccess --enable "kitty,Muxy,sshd-keygen-wrapper,Terminal"
  '';
}
