{ config, pkgs, ... }:

{
  local.tools.settings.settingsctl = {
    path = "${pkgs.settingsctl}/bin/settings";
    fullDiskAccess = [
      "kitty"
      "Muxy"
      "sshd-keygen-wrapper"
      "Terminal"
    ];
    accessibility = [
      "Amethyst"
      "bash"
      "Hammerspoon"
      "kitty"
      "Mac Mouse Fix Helper"
      "Muxy"
      "Terminal"
    ];
    loginItems = [
      "Amethyst"
      "Bitwarden"
      "Hammerspoon"
      "Mac Mouse Fix"
      "${config.home.homeDirectory}/Applications/Home Manager Apps/NextDNS.app"
    ];
  };
}
