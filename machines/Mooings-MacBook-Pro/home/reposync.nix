{ config, ... }:
{
  local.services.reposync = {
    enable = true;
    repositories = [
      {
        path = "${config.home.homeDirectory}/Sources/github.com/ivankovnatsky/nix-config";
        remoteUrl = "https://github.com/ivankovnatsky/nix-config.git";
      }
    ];
  };
}
