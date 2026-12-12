{ ... }:

{
  imports = [
    ../../../home/flags.nix
    ../../../home/nixvim
    ../../../home/nixvim.nix
    ../../../home/nixvim/plugins/gpg-nvim
    ../../../home/rebuild-diff.nix
    ../../../modules/flags
    ../../../modules/inventory
    ../../.mooing/home/flags.nix
    ../../.mooing/home/man.nix
    ../../.mooing/home/nix-direnv.nix
    ../../.mooing/home/packages.nix
    ../../.mooing/home/pi.nix
    ../../.mooing/home/sops.nix
    ../../.mooing/home/tools.nix
  ];
}
