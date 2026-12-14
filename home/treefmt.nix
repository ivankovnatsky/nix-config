{
  pkgs,
  ...
}:

{
  home.packages = with pkgs; [
    deadnix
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
