{
  imports = [
    ../../../../darwin/darwin.nix
    ../../../../darwin/flags.nix
    ../../../../darwin/homebrew-shellenv.nix
    ../../../../darwin/security.nix
    ../../../../darwin/shell.nix
    ../../../../modules/flags
    ../../../../modules/inventory
    ../../../../system/documentation.nix
    ./info.nix
    ./shells.nix
  ];
}
