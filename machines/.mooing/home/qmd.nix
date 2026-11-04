{ config, ... }:
{
  local.agentSessions.enable = true;

  # Runs at :30, after brctl-download-notes (:00) pulls the vault down from iCloud.
  local.qmd = {
    enable = true;
    collections.notes = {
      path = "${config.home.homeDirectory}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes";
    };
  };
}
