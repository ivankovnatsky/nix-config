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
    ../../.mooing/darwin/dns.nix
    ../../.mooing/darwin/firefox-policies.nix
    ../../.mooing/darwin/hotspot.nix
    ../../.mooing/darwin/info.nix
    ./users.nix
  ];

  flags.packagesFromTools = true;
}
