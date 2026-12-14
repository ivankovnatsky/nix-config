{
  imports = [
    ../../../../home/direnv.nix
    ../../../../modules/home/notifications
    ../../../../modules/home/reposync
    ./notifications.nix
    ./reposync.nix
    ./syncthing.nix
  ];
}
