{
  config,
  lib,
  pkgs,
  ...
}:

{
  home.packages =
    with pkgs;
    [
      deadnix
    ]
    ++ lib.optionals (!config.flags.preferHomebrew) [
      treefmt
      prettier
      gofumpt
      golangci-lint
      nixfmt
      statix
      ruff
      shellcheck
      shfmt
      stylua
    ];
}
