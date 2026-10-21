{ config, lib, ... }:

{
  # Terminal.app keeps the font as an archived NSFont inside its profile
  # plist, so set it through AppleScript. Same font as kitty (home/kitty).
  # Basic is the only built-in profile without its own colors, so it
  # follows the system light/dark appearance.
  home.activation.terminalAppFont = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run /usr/bin/osascript \
      -e 'tell application "Terminal"' \
      -e 'set default settings to settings set "Basic"' \
      -e 'set startup settings to settings set "Basic"' \
      -e 'set font name of default settings to "${config.flags.fontGeneral}"' \
      -e 'set font size of default settings to 13' \
      -e 'end tell' >/dev/null
  '';

  # "When the shell exits": Close if the shell exited cleanly (1), and
  # "Use Option as Meta": Both Option keys (1). Not scriptable and nested
  # in the profile, so edit an export and import it back. A running
  # Terminal.app keeps its old values until relaunched. Skipped while
  # Terminal.app has no prefs yet.
  home.activation.terminalAppShellExit = lib.hm.dag.entryAfter [ "terminalAppFont" ] ''
    if profile=$(/usr/bin/defaults read com.apple.Terminal "Default Window Settings" 2>/dev/null); then
      key=":Window Settings:$profile"
      plist=$(mktemp)
      /usr/bin/defaults export com.apple.Terminal "$plist"
      /usr/libexec/PlistBuddy -c "Delete '$key:shellExitAction'" "$plist" 2>/dev/null || true
      /usr/libexec/PlistBuddy -c "Add '$key:shellExitAction' integer 1" "$plist"
      /usr/libexec/PlistBuddy -c "Delete '$key:useOptionAsMetaKey'" "$plist" 2>/dev/null || true
      /usr/libexec/PlistBuddy -c "Add '$key:useOptionAsMetaKey' integer 1" "$plist"
      run /usr/bin/defaults import com.apple.Terminal "$plist"
      rm -f "$plist"
    fi
  '';
}
