{
  imports = [
    ../../../../modules/home/launchd
    ../../../../modules/home/notifications
    ../../../../modules/home/reposync
    ./arr-mgmt.nix
    ./jellyfin-mgmt.nix
    ./notifications.nix
    ./reposync.nix
    ./syncthing.nix
  ];
}
