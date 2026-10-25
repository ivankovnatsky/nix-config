{ open-webui, python3 }:

let
  python = python3.override {
    self = python;
    packageOverrides = pyfinal: _pyprev: {
      mcp = pyfinal.callPackage ./mcp.nix { };
    };
  };
in
open-webui.override { python3Packages = python.pkgs; }
