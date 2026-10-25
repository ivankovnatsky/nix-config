{
  config,
  lib,
  ...
}:

let
  user = config.system.primaryUser;
  location = "${config.users.users.${user}.home}/Screenshots";
  dir = lib.escapeShellArg location;
in
{
  system.defaults.screencapture.location = location;

  # macOS 27 screencapture/screencaptureui read per-target keys, not `location`.
  system.defaults.CustomUserPreferences."com.apple.screencapture" = {
    location-screenshot = location;
    location-screenrecording = location;
  };

  # nix-darwin only writes the default; screencapture needs the directory.
  system.activationScripts.postActivation.text = ''
    [ -d ${dir} ] || install -d -o ${lib.escapeShellArg user} -g staff ${dir}

    # screencaptureui caches the location; restart it so a changed default applies.
    killall screencaptureui 2>/dev/null || true
  '';
}
