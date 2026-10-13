{ pkgs, ... }:

{
  # Only toggles apps already listed under Full Disk Access; add new ones with
  # "+" once by hand.
  system.activationScripts.postActivation.text = ''
    ${pkgs.settingsctl}/bin/settings fulldiskaccess --enable "kitty,Muxy,sshd-keygen-wrapper,Terminal"
  '';
}
