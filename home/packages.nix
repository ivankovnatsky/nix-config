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
      genpass
      go-grip
      ssh-to-age
    ]
    ++ lib.optionals (!config.flags.preferHomebrew) [
      age
      aria2
      pre-commit
      rumdl
      delta
      dust
      ffmpeg
      ggh
      gitleaks
      gofumpt
      golangci-lint
      hyperfine
      jq
      prettier
      nodejs
      pigz
      poppler-utils
      ruff
      shellcheck
      shfmt
      sops
      stylua
      tree
      wget
      zoxide
      uv
    ];
}
