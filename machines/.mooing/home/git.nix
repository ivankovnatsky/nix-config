{
  config,
  lib,
  osConfig,
  ...
}:
{
  # Mooing repos get this machine's sops identity, everything else falls back to
  # the GitHub identity in home/git/config. The host is a secret, so the
  # condition itself is rendered from sops; `includeIf` works inside an
  # include just as it does at the top level.
  sops.templates."git-mooing-identity".content = ''
    [includeIf "gitdir:~/Sources/${config.sops.placeholder."gh/host"}/"]
      path = ${osConfig.sops.templates."git-identity".path}
  '';

  programs.git.includes = lib.mkAfter [
    { inherit (config.sops.templates."git-mooing-identity") path; }
  ];
}
