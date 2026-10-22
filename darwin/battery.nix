{ config, ... }:

let
  user = config.system.primaryUser;
  # No defaults/pmset key for the Charge Limit slider; a Shortcuts action can
  # set it. Create the shortcut by hand once per Mac; skipped if missing.
  chargeLimitShortcut = "Set Battery Charge Limit";
  asUser = ''launchctl asuser "$(id -u -- ${user})" sudo --user=${user} --'';
in
{
  # Laptops only; Mac mini has no battery
  system.defaults.controlcenter.BatteryShowPercentage = true;

  system.activationScripts.postActivation.text = ''
    if ${asUser} shortcuts list | grep -Fxq '${chargeLimitShortcut}'; then
      echo >&2 "setting battery charge limit..."
      ${asUser} shortcuts run '${chargeLimitShortcut}' || true
    fi
  '';
}
