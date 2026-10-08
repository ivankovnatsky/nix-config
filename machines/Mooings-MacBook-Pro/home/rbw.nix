{
  config,
  osConfig,
  pkgs,
  ...
}:
{
  programs.rbw = {
    enable = true;
    package = pkgs.rbw.override { withFzf = true; };
  };

  home.file."Library/Application Support/rbw/config.json".source =
    config.lib.file.mkOutOfStoreSymlink
      osConfig.sops.templates."rbw-config.json".path;
}
