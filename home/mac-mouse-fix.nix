{
  # The app writes this file itself (it also holds the license); set only this key.
  local.tools.settings.plist."~/Library/Application Support/com.nuebling.mac-mouse-fix/config.plist" =
    {
      "General:showMenuBarItem" = false;
    };
}
