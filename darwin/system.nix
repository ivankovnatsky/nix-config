{ pkgs, ... }:

let
  appearanceInit = pkgs.writeShellScript "appearance-init" ''
    ${pkgs.settingsctl}/bin/settings appearance --init
  '';
  marker = "/var/lib/nix-config/appearance-init";
in
{
  system = {
    # Runs only when the script changes; the symlink records the last run.
    activationScripts.postActivation.text = ''
      if [ "$(readlink ${marker})" != ${appearanceInit} ]; then
        ${appearanceInit} && mkdir -p "$(dirname ${marker})" && ln -sfn ${appearanceInit} ${marker}
      fi
    '';
  };
}
