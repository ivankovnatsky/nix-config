{ config, lib, ... }:

let
  # Absolute path: ~/.npm/bin is on PATH only in interactive shells
  hunkPager = "LESS=R ${config.local.tools.toolsPrefix}/.npm/bin/hunk pager";
in
{
  local.tools.settings.npm.packages.hunkdiff.binary = "hunk";

  home.file.".config/hunk/config.toml".text = ''
    mode = "unified"
    wrap_lines = true
    # Follow kitty's palette and background, like plain terminal output
    theme = "terminal"
    transparent_background = true
  '';

  # Delta stays for blame and `git add -p`: hunk passes those through uncolored
  programs.git.iniContent = {
    # Above home/git's mkForce delta pager
    core.pager = lib.mkOverride 49 hunkPager;
    pager = lib.genAttrs [ "diff" "log" "show" ] (_: lib.mkForce hunkPager);
  };
}
