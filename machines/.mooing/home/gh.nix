{
  config,
  lib,
  pkgs,
  ...
}:
{
  # GitHub Enterprise host; kept in sops (key: gh.host).
  sops.secrets."gh/host" = { };

  # git uses gh as the HTTPS credential helper for the GHE host.
  sops.templates."git-gh-host".content = ''
    [credential "https://${config.sops.placeholder."gh/host"}"]
      helper =
      helper = ${pkgs.gh}/bin/gh auth git-credential
  '';

  programs.git.includes = lib.mkAfter [
    { inherit (config.sops.templates."git-gh-host") path; }
  ];

  # Log in manually instead of home/git's interactive prompt:
  #   gh auth login --hostname <gh.host> --web
  #   gh auth login --hostname github.com --with-token (README)
  home.activation.ghAuth = lib.mkForce (lib.hm.dag.entryAfter [ "writeBoundary" ] "");
}
