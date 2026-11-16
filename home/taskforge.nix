{ config, lib, ... }:
{
  home.sessionVariables.TASKFORGE_VAULT = lib.mkDefault "${config.home.homeDirectory}/Notes";

  local.tools.settings.npm.packages."taskforge-md" = {
    binary = "taskforge";
  };
}
