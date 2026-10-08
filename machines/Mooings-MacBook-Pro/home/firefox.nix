{ pkgs, ... }:
{
  programs.firefox.profiles."default" = {
    extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
      bitwarden
    ];

    # Use the system resolver (NextDNS app) instead of Firefox's own DoH.
    settings."network.trr.mode" = 5;
  };
}
