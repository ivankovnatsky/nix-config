{ config, pkgs, ... }:
{
  home.file = {
    # tools-config fetches it; nixvim would write it too.
    "${config.xdg.configHome}/nvim/spell/uk.utf-8.spl".enable = false;
    # tools-config's kitty common.conf runs the kitten from the nvim pack path.
    ".local/share/nvim/site/pack/core/opt/kitty-scrollback.nvim".source =
      pkgs.vimPlugins.kitty-scrollback-nvim;
  };
}
