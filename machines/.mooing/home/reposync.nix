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
        path = "${config.home.homeDirectory}/Sources/github.com/ivankovnatsky/tools";
        remote = "origin";
        remoteUrl = "https://github.com/ivankovnatsky/tools.git";
        branch = "main";
      }
      {
        path = "${config.home.homeDirectory}/Sources/github.com/ivankovnatsky/tools-config";
        remote = "origin";
        remoteUrl = "https://github.com/ivankovnatsky/tools-config.git";
        branch = "main";
      }
      {
        # Shared between the laptops through a git bundle on iCloud Drive;
        # no git server involved. Nothing is tracked until force-added.
        path = config.home.homeDirectory;
        remote = "icloud";
        bundleFile = "${config.home.homeDirectory}/Library/Mobile Documents/com~apple~CloudDocs/Data/GitSync/home/home.bundle";
        gitignore = [ "*" ];
      }
      {
        # Obsidian vault on iCloud Drive; the git dir stays outside it.
        # iCloud delivers the files before the bundle delivers the commits,
        # so autoStage lets the ff-only pull through; review with
        # `git diff HEAD`.
        name = "notes";
        path = "${config.home.homeDirectory}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes";
        gitDir = "${config.home.homeDirectory}/Sources/local/notes.git";
        remote = "icloud";
        bundleFile = "${config.home.homeDirectory}/Library/Mobile Documents/com~apple~CloudDocs/Data/GitSync/notes/notes.bundle";
        autoStage = true;
        # Into <gitDir>/info/exclude; the vault's own .gitignore covers the rest.
        gitignore = [ ".stfolder" ];
      }
    ];
  };
}
