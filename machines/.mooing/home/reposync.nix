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
        # Shared between the laptops through a git bundle on iCloud Drive;
        # no git server involved. Nothing is tracked until force-added.
        path = config.home.homeDirectory;
        remote = "icloud";
        bundleFile = "${config.home.homeDirectory}/Library/Mobile Documents/com~apple~CloudDocs/Data/GitSync/home/home.bundle";
        gitignore = [ "*" ];
      }
    ];
  };
}
