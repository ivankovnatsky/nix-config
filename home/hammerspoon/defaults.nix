{
  # Launch at login is set per host in login-items.nix.
  targets.darwin.defaults."org.hammerspoon.Hammerspoon" = {
    SUEnableAutomaticChecks = false;
    SUAutomaticallyUpdate = false;
    SUSendProfileInfo = false;
    MJShowDockIconKey = false;
    MJShowMenuIconKey = true;
    MJKeepConsoleOnTopKey = false;
    HSUploadCrashData = false;
  };
}
