{
  local.tools.settings.npm.packages.hunkdiff.binary = "hunk";

  home.file.".config/hunk/config.toml".text = ''
    mode = "unified"
  '';
}
