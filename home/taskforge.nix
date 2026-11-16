{ config, lib, ... }:
{
  home.sessionVariables.TASKFORGE_VAULT = lib.mkDefault "${config.home.homeDirectory}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes";

  local.tools.settings.npm.packages."taskforge-md" = {
    binary = "taskforge";
  };
}
