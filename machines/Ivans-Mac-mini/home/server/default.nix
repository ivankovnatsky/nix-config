{
  imports = [
    ../../../../modules/home/arr-mgmt
    ../../../../modules/home/beszel-mgmt
    ../../../../modules/home/jellyfin-mgmt
    ../../../../modules/home/launchd
    ./beszel.nix
    ./forgejo
    ./gatus.nix
    ./jellyfin
    ./media
    ./navidrome
    ./power.nix
    ./stash
  ];
}
