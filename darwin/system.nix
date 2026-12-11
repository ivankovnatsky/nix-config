{ config, pkgs, ... }:

let
  settings = "${config.flags.toolsBin}/settings";
  appearanceInit = pkgs.writeShellScript "appearance-init" ''
    if [ ! -x ${settings} ]; then
      echo "appearance init: ${settings} missing (tools deploy installs it); skipping" >&2
      exit 1
    fi
    /usr/bin/sudo -u ${config.system.primaryUser} --set-home ${settings} appearance --init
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
