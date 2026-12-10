{ pkgs, ... }:

{
  # Runtimes for user-level installs done by the standalone tools CLI (npm, uv, curl installers).
  config = {
    environment.systemPackages = with pkgs; [
      bash
      curl
      git
      perl
    ];

    programs.nix-ld.enable = true;
    programs.nix-ld.libraries = with pkgs; [
      stdenv.cc.cc
      zlib
      fuse3
      icu
      nss
      openssl
      bash
      curl
      expat
      git
      nodejs
      perl
    ];
  };
}
