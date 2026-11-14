{
  # The defaults key is read only at app launch; this applies it on config reload.
  home.file.".hammerspoon/init.lua".text = ''
    hs.menuIcon(false)
  '';

  # Launch at login is set per host in login-items.nix.
  targets.darwin.defaults."org.hammerspoon.Hammerspoon" = {
    SUEnableAutomaticChecks = false;
    SUAutomaticallyUpdate = false;
    SUSendProfileInfo = false;
    MJShowDockIconKey = false;
    MJShowMenuIconKey = false;
    MJKeepConsoleOnTopKey = false;
    HSUploadCrashData = false;
  };
}
