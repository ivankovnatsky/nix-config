{
  imports = [
    ../../../darwin/battery.nix
    ../../../darwin/darwin.nix
    ../../../darwin/flags.nix
    ../../../darwin/git.nix
    # ../../../darwin/homebrew.nix
    ../../../darwin/homebrew-shellenv.nix
    ../../../darwin/nix.nix
    ../../../darwin/security.nix
    ../../../darwin/shell.nix
    ../../../darwin/users.nix
    ../../../modules/darwin/launchd
    ../../../modules/flags
    ../../../modules/inventory
    ../../../system/documentation.nix
    ../../../system/time.nix
    ./dns.nix
    ./firefox-policies.nix
    ./hotspot.nix
    ./info.nix
    ./users.nix
  ];

  flags.packagesFromTools = true;
}
