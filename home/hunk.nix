{
  local.tools.settings.npm.packages.hunkdiff.binary = "hunk";

  home.file.".config/hunk/config.toml".text = ''
    mode = "unified"
    wrap_lines = true
    # Follow kitty's palette and background, like plain terminal output
    theme = "terminal"
    transparent_background = true
  '';
}
