# App dotfiles tools-config deploys on this host; shared modules imported
# here still write them for the other Macs.
{
  home.file.".hammerspoon/init.lua".enable = false;

  # Amethyst update prefs; tools-config writes amethyst.yml.
  targets.darwin.defaults."com.amethyst.Amethyst" = {
    SUEnableAutomaticChecks = false;
    SUAutomaticallyUpdate = false;
  };

  # From home-manager's firefox module, which also writes the profile.
  targets.darwin.defaults."org.mozilla.firefox.plist".EnterprisePoliciesEnabled = true;
}
