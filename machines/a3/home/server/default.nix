{
  imports = [
    ../../../../modules/home/launchd
    ../../../../modules/home/notifications
    ../../../../modules/home/reposync
    ../../../../home/direnv.nix
    ./notifications.nix
    ./reposync.nix
    ./syncthing.nix
  ];
}
