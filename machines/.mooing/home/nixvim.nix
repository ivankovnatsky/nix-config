{ lib, ... }:
{
  # No Unison bridge to ~/Notes on this machine; use the Obsidian iCloud vault
  # directly.
  programs.nixvim.plugins.obsidian.settings.workspaces = lib.mkForce [
    {
      name = "Notes";
      path = "~/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes";
    }
  ];
}
