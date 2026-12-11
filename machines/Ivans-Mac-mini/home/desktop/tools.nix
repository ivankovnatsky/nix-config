# App dotfiles tools-config deploys on this host; shared modules imported
# here still write them for the other Macs.
{ lib, pkgs, ... }:
{
  home.file = {
    ".hammerspoon/init.lua".enable = false;
    ".gnupg/gpg-agent.conf".enable = false;
    "Library/Application Support/go/env".enable = lib.mkForce false;
    # shared kitty common.conf runs the kitten from the nvim pack path.
    ".local/share/nvim/site/pack/core/opt/kitty-scrollback.nvim".source =
      pkgs.vimPlugins.kitty-scrollback-nvim;
  };

  # From home/amethyst, which also writes amethyst.yml and init.lua.
  targets.darwin.defaults."com.amethyst.Amethyst" = {
    SUEnableAutomaticChecks = false;
    SUAutomaticallyUpdate = false;
  };

  # From home-manager's firefox module, which also writes the profile.
  targets.darwin.defaults."org.mozilla.firefox.plist".EnterprisePoliciesEnabled = true;
}
