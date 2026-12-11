# Requires: System Settings > Privacy & Security > Accessibility > allow Terminal
{ config, ... }:

{
  local.launchd.services.quit-mac-mouse-fix = {
    enable = true;
    # mini's toolsBin is on the external volume.
    waitForPath = config.flags.toolsBin;
    command = "${config.flags.toolsBin}/settings windows quit --wait 10 'Mac Mouse Fix'";
    runAtLoad = true;
    keepAlive = false;
  };
}
