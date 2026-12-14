{ inputs, ... }:
{
  nixosConfigurations = import ./nixos.nix { inherit inputs; };
}
