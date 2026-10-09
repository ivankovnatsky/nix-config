{ lib, ... }:
{
  flags = {
    # Overrides the "home" default from home/flags.nix.
    purpose = lib.mkForce "work";
  };
}
