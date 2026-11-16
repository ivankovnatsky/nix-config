{ config, ... }:
{
  # No Unison bridge to ~/Notes on this machine; use the Obsidian iCloud vault
  home.sessionVariables.TASKFORGE_VAULT = "${config.home.homeDirectory}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes";
}
