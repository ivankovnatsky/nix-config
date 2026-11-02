{ lib, ... }:

{
  # Hide the menu bar item. The app writes config.plist itself (it also holds
  # the license), so set only this key. Skipped until the app has a config.
  home.activation.macMouseFixMenuBar = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    plist="$HOME/Library/Application Support/com.nuebling.mac-mouse-fix/config.plist"
    if [ -f "$plist" ]; then
      run /usr/libexec/PlistBuddy -c "Set :General:showMenuBarItem false" "$plist"
    fi
  '';
}
