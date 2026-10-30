{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      cleanup = "zap";
    };
    global.brewfile = true;
    brews = [
      # fish-from-nix on aarch64-darwin ships with invalid linker-signed
      # adhoc cdhash from cache.nixos.org → SIGKILL at exec. See
      # Notes/Configs/NixConfig/Issues/NixStoreExternalDiskDarwinFragility.md
      # Session 5. Use brew fish until upstream fix lands.
      "fish"
      # Since nix places it's new installs under newly generated nix store
      # path, we can't relay on nixpkgs pam-reattach, because after nixpkgs
      # upgrades PAM auth is broken for a common user. To fix it we need to
      # enable root user and edit /private/etc/pam.d/sudo to unblock auth.
      "pam-reattach"
      "mpv"
      "zapp"
      "macmon"
      "grip"
      "typos-cli"
      "age"
      "aria2"
      "pre-commit"
      "rumdl"
      "git-delta"
      "dust"
      "ggh"
      "gitleaks"
      "gofumpt"
      "golangci-lint"
      "jq"
      "prettier"
      "node"
      "pigz"
      "poppler"
      "ruff"
      "rclone"
      "shellcheck"
      "shfmt"
      "sops"
      "stylua"
      "tree"
      "wget"
      "zoxide"
      "uv"
      "bat"
      "btop"
      "duf"
      "erdtree"
      "exiftool"
      "fzf"
      "imagemagick"
      "magic-wormhole"
      "pandoc"
      "parallel"
      "pv"
      "ripgrep"
      "rust-analyzer"
      "swiftformat"
      "typst"
      "typstyle"
      "watchman"
      "forgit"
      "autossh"
      "delve"
      "fd"
      "ffmpegthumbnailer"
      "ghorg"
      "ghq"
      "git-crypt"
      "git-extras"
      "git-filter-repo"
      "go"
      "gopls"
      "grc"
      "lsd"
      "nixfmt"
      "nushell"
      "ranger"
      "staticcheck"
      "statix"
      "treefmt"
      "yazi"
    ];
    casks = [
      "losslessswitcher"
      "firefox@developer-edition"
      "mullvad-vpn"
      "bitwarden"
      # cleanup = "zap": removing this line runs the cask's zap stanza on next
      # rebuild. Before removing, check `brew info --cask --json=v2 claude`
      # zap paths do not include ~/.claude, ~/.claude.json or other CLI dirs.
      "claude"
      "whatsapp"
      "hammerspoon"
      "kitty"
      "muxy-app/tap/muxy"
      "mac-mouse-fix"
      "obsidian"
      "silicon-labs-vcp-driver"
    ];
    masApps = {
      "TaskForge - Obsidian Tasks" = 6744716215;
    };
  };
}
