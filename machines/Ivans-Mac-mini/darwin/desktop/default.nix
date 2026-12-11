{
  imports = [
    ../../../../darwin/darwin.nix
    ../../../../darwin/flags.nix
    ../../../../darwin/fonts.nix
    ../../../../darwin/homebrew-shellenv.nix
    ../../../../darwin/security.nix
    ../../../../darwin/shell.nix
    ../../../../darwin/users.nix
    ../../../../modules/flags
    ../../../../modules/inventory
    ../../../../system/documentation.nix
    ./spotlight.nix
    ./users.nix
  ];
}
