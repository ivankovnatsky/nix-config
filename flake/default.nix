{ inputs, ... }:
let
  machines = import ./machines { inherit inputs; };

  forAllSystems = inputs.flake-utils.lib.eachDefaultSystem;
in
{
  inherit (machines) darwinConfigurations nixosConfigurations;
  overlay = import ./overlay.nix { inherit inputs; };
}
// forAllSystems (
  system:
  let
    pkgs = import inputs.nixpkgs-master-pinned { inherit system; };
    # Built against vanilla pkgs (no inputs.self.overlay) — fine while
    # rebuild only depends on upstream watchman/python3. If it ever pulls
    # an overlay-overridden package, switch to overlaid pkgs here.
    rebuildPkg = pkgs.callPackage (inputs.tools + "/packages/rebuild") { };
  in
  {
    packages.rebuild = rebuildPkg;
    apps.rebuild = {
      type = "app";
      program = "${rebuildPkg}/bin/rebuild";
    };
  }
)
