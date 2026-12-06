{ pkgs, ... }:

{
  # Laptops only; Mac mini has no battery
  system.defaults.controlcenter.BatteryShowPercentage = true;

  # No defaults/pmset key for the Charge Limit slider; a Shortcuts action can
  # set it. Create the shortcut by hand once per Mac; skipped if missing.
  # Runs at login and when this agent changes. The command is a store path so
  # the tools cutover (nixDarwin.takeOver) removes this agent.
  launchd.user.agents.battery-charge-limit.serviceConfig = {
    ProgramArguments = [
      "${pkgs.writeShellScript "battery-charge-limit" ''
        if /usr/bin/shortcuts list | /usr/bin/grep -Fxq "Set Battery Charge Limit"; then
          /usr/bin/shortcuts run "Set Battery Charge Limit"
        fi
      ''}"
    ];
    RunAtLoad = true;
    KeepAlive = false;
  };
}
