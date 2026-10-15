{ config, ... }:

{
  # Tools pinned per repo in .config/mise/config.toml.
  programs.mise = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    enableFishIntegration = config.flags.enableFishShell;
    globalConfig.settings.trusted_config_paths = [
      "${config.home.homeDirectory}/Sources"
      "${config.home.homeDirectory}/Worktrees"
    ];
  };

  programs.direnv.mise.enable = true;
}
