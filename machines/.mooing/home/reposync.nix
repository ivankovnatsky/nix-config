{ config, ... }:
{
  local.services.reposync = {
    enable = true;
    repositories = [
      {
        path = "${config.home.homeDirectory}/Sources/github.com/ivankovnatsky/nix-config";
        remoteUrl = "https://github.com/ivankovnatsky/nix-config.git";
      }
      {
        # Local-only for now: no remote, so reposync just keeps the repo and
        # its ignore file in place. Nothing is tracked until force-added.
        path = config.home.homeDirectory;
        gitignore = [ "*" ];
      }
    ];
  };
}
