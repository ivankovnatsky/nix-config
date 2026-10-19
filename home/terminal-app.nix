{ config, lib, ... }:

{
  # Terminal.app keeps the font as an archived NSFont inside its profile
  # plist, so set it through AppleScript. Same font as kitty (home/kitty).
  home.activation.terminalAppFont = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run /usr/bin/osascript \
      -e 'tell application "Terminal"' \
      -e 'set font name of default settings to "${config.flags.fontGeneral}"' \
      -e 'set font size of default settings to 13' \
      -e 'end tell' >/dev/null
  '';

  # "When the shell exits": Close if the shell exited cleanly (1).
  # Not scriptable and nested in the profile, so edit an export and
  # import it back. Skipped while Terminal.app has no prefs yet.
  home.activation.terminalAppShellExit = lib.hm.dag.entryAfter [ "terminalAppFont" ] ''
    if profile=$(/usr/bin/defaults read com.apple.Terminal "Default Window Settings" 2>/dev/null); then
      key=":Window Settings:$profile:shellExitAction"
      plist=$(mktemp)
      /usr/bin/defaults export com.apple.Terminal "$plist"
      /usr/libexec/PlistBuddy -c "Delete '$key'" "$plist" 2>/dev/null || true
      /usr/libexec/PlistBuddy -c "Add '$key' integer 1" "$plist"
      run /usr/bin/defaults import com.apple.Terminal "$plist"
      rm -f "$plist"
    fi
  '';
}
