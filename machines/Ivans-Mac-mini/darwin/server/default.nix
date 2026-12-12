{
  imports = [
    ../../../../darwin/darwin.nix
    ../../../../darwin/shell.nix
    ../../../../modules/flags
    ../../../../modules/inventory
    ../../../../system/documentation.nix
    ../../../../system/sops-secrets.nix
    ../../../../system/time.nix
    ./flags.nix
    ./git.nix
    ./nix.nix
    ./openssh.nix
    ./power.nix
  ];
}
