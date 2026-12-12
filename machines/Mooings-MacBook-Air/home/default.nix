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
    ./flags.nix
    ./man.nix
    ./nix-direnv.nix
    ./packages.nix
    ./pi.nix
    ./sops.nix
    ./tools.nix
  ];
}
