{
  config,
  lib,
  pkgs,
  ...
}:

let
  profileScript = pkgs.writeShellScript "terminal-app-profile" ''
    set -euo pipefail

    # Terminal.app keeps the font as an archived NSFont inside its profile
    # plist, so set it through AppleScript. Same font as kitty (home/kitty).
    # Basic is the only built-in profile without its own colors, so it
    # follows the system light/dark appearance.
    /usr/bin/osascript \
      -e 'tell application "Terminal"' \
      -e 'set default settings to settings set "Basic"' \
      -e 'set startup settings to settings set "Basic"' \
      -e 'set font name of default settings to "${config.flags.fontGeneral}"' \
      -e 'set font size of default settings to 13' \
      -e 'end tell' >/dev/null

    # "When the shell exits": Close if the shell exited cleanly (1), and
    # "Use Option as Meta": Both Option keys (1). Not scriptable and nested
    # in the profile, so edit an export and import it back. A running
    # Terminal.app keeps its old values until relaunched.
    if ! profile=$(/usr/bin/defaults read com.apple.Terminal "Default Window Settings"); then
      echo >&2 "terminal-app-profile: Terminal.app has no prefs yet, retrying next switch"
      exit 1
    fi
    key=":Window Settings:$profile"
    plist=$(mktemp)
    trap 'rm -f "$plist"' EXIT
    /usr/bin/defaults export com.apple.Terminal "$plist"
    /usr/libexec/PlistBuddy -c "Delete '$key:shellExitAction'" "$plist" 2>/dev/null || true
    /usr/libexec/PlistBuddy -c "Add '$key:shellExitAction' integer 1" "$plist"
    /usr/libexec/PlistBuddy -c "Delete '$key:useOptionAsMetaKey'" "$plist" 2>/dev/null || true
    /usr/libexec/PlistBuddy -c "Add '$key:useOptionAsMetaKey' integer 1" "$plist"
    /usr/bin/defaults import com.apple.Terminal "$plist"
  '';
  marker = "${config.xdg.stateHome}/nix-config/terminal-app-profile";
in
{
  # Runs only when the script changes; the symlink records the last run.
  home.activation.terminalAppProfile = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ "$(readlink "${marker}")" != ${profileScript} ]; then
      if run ${profileScript}; then
        run mkdir -p "$(dirname "${marker}")"
        run ln -sfn ${profileScript} "${marker}"
      fi
    fi
  '';
}
