{
  config,
  lib,
  pkgs,
  ...
}:
let
  host = config.sops.placeholder."gh/host";
in
{
  home.packages = lib.optionals (!config.flags.preferHomebrew) [ pkgs.ghorg ];

  # https://github.com/gabrie30/ghorg/blob/master/sample-conf.yaml
  # GHE org clones; host from sops (gh.host, declared in gh.nix).
  sops.templates."ghorg-conf.yaml".content = ''
    # General Configuration
    GHORG_SCM_TYPE: github
    GHORG_CLONE_PROTOCOL: https
    GHORG_CLONE_TYPE: org
    GHORG_NO_CLEAN: true
    GHORG_FETCH_ALL: true
    GHORG_QUIET: true
    GHORG_ABSOLUTE_PATH_TO_CLONE_TO: ${config.home.homeDirectory}/Sources/${host}
    GHORG_SKIP_ARCHIVED: true # Skip archived repositories

    # GitHub Configuration
    GHORG_SCM_BASE_URL: https://${host}
    # Reuse the gh login (gh auth login --hostname <gh.host>)
    GHORG_TOKEN_CMD: ${pkgs.gh}/bin/gh auth token --hostname ${host}
  '';

  home.file.".config/ghorg/conf.yaml".source =
    config.lib.file.mkOutOfStoreSymlink
      config.sops.templates."ghorg-conf.yaml".path;
}
