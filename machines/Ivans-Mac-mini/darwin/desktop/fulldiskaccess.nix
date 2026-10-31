{ pkgs, ... }:

{
  system.activationScripts.postActivation.text = ''
    ${pkgs.settingsctl}/bin/settings fulldiskaccess --enable "bash,Claude,determinate-nixd,kitty,Muxy,smbd,sops-install-secrets,Terminal"
  '';
}
