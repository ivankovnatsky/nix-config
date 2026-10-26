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
      home-manager
      mkpasswd
      syncthing
      zsh-forgit
    ]
    ++ lib.optionals (!config.flags.preferHomebrew) [
      bat
      btop
      cargo
      duf
      erdtree
      exiftool
      fzf
      imagemagick
      magic-wormhole
      nixfmt
      pandoc
      parallel
      pv
      ripgrep
      rust-analyzer
      rustc
      swiftformat
      typst
      typstyle
      watchman
    ];
}
