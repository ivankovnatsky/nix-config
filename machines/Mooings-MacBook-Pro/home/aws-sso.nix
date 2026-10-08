{ config, osConfig, ... }:
{
  home.file.".aws-sso/config.yaml".source =
    config.lib.file.mkOutOfStoreSymlink
      osConfig.sops.templates."aws-sso-config.yaml".path;
}
