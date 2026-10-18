{
  imports = [
    ../../../modules/flags
    ../../../modules/inventory
    ../../../modules/nixos/syncthing-mgmt
    ../../../modules/nixos/tools
    ../../../system/nix.nix
    ../../../system/sops-secrets.nix
    ./desktop
    ./server
  ];
}
