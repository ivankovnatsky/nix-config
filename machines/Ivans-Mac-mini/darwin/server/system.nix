{ config, ... }:

let
  settings = "${config.flags.toolsBin}/settings";
in
{
  system = {
    activationScripts.postActivation.text = ''
      if [ -x ${settings} ]; then
        /usr/bin/sudo -u ${config.system.primaryUser} --set-home ${settings} location --init
      else
        echo "location init: ${settings} missing (tools deploy installs it); skipping" >&2
      fi
    '';

    defaults = {
      CustomUserPreferences = {
        # Disable Apple Intelligence
        # FIXME: Storage is not cleaned yet!
        # https://www.reddit.com/r/MacOS/comments/1id8tns/turning_off_apple_intelligence_from_terminal/
        "com.apple.CloudSubscriptionFeatures.optIn" = {
          "device" = false;
          "auto_opt_in" = false;
        };
      };
    };
  };
}
