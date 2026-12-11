{ config, ... }:

let
  settings = "${config.flags.toolsBin}/settings";
in
{
  # macOS stores scaling preferences per display configuration. If a new
  # arrangement is encountered (e.g., opening lid with external monitor for the
  # first time), run `settings scaling --init` manually to register it.
  system.activationScripts.postActivation.text = ''
    if [ -x ${settings} ]; then
      /usr/bin/sudo -u ${config.system.primaryUser} --set-home ${settings} scaling --init
    else
      echo "scaling init: ${settings} missing (tools deploy installs it); skipping" >&2
    fi
  '';
}
