{
  imports = [
    ../../../../darwin/unison.nix
    ../../../../modules/home/launchd
    ../../../../modules/home/notifications
    ../../../../modules/home/tools
    ../../../../modules/home/unison
    ./anker-monitor.nix
    ./forgejo
    ./gatus.nix
    ./notifications.nix
    ./podservice.nix
    ./power.nix
    ./reposync.nix
    ./stash
    ./syncthing-mgmt.nix
  ];
}
