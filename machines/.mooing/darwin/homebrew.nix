{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      # Cleanup runs after install, so swapping a cask for one it conflicts
      # with (e.g. kitty@nightly -> kitty) fails the rebuild. Run
      # `brew uninstall --cask <old>` by hand first.
      cleanup = "zap";
      # Without it rebuilds pass --no-upgrade, so installed casks never update.
      upgrade = true;
    };
    global.brewfile = true;
    brews = [
      "displayplacer"
      "gcx"
      "mpv"
      "openclaw/tap/peekaboo"
      "raine/workmux/workmux"
      # Since nix places it's new installs under newly generated nix store
      # path, we can't relay on nixpkgs pam-reattach, because after nixpkgs
      # upgrades PAM auth is broken for a common user. To fix it we need to
      # enable root user and edit /private/etc/pam.d/sudo to unblock auth.
      "pam-reattach"
      "rclone"
      "zapp"
      "macmon"
      "age"
      "argocd"
      "aria2"
      "aws-cdk"
      "aws-sso-cli"
      "awscli"
      "bat"
      "btop"
      "bun"
      "curlie"
      "delve"
      "doggo"
      "duf"
      "dust"
      "erdtree"
      "exiftool"
      "fd"
      "ffmpeg"
      "ffmpegthumbnailer"
      "ggh"
      "ghorg"
      "ghq"
      "git"
      "git-crypt"
      "git-extras"
      "git-filter-repo"
      "gitleaks"
      "go"
      "gofumpt"
      "golangci-lint"
      "gopls"
      "grc"
      "hadolint"
      "hyperfine"
      "imagemagick"
      "jira-cli"
      "jq"
      "k9s"
      "krew"
      "kubecolor"
      "kubectx"
      "kubernetes-cli"
      "kustomize"
      "ldns"
      "lsd"
      "magic-wormhole"
      "mas"
      "nixfmt"
      "node"
      "nushell"
      "pandoc"
      "parallel"
      "pigz"
      "poppler"
      "pre-commit"
      "prettier"
      "pv"
      "ranger"
      "ripgrep"
      "ruff"
      "rumdl"
      "rust"
      "rust-analyzer"
      "shellcheck"
      "shfmt"
      "sops"
      "staticcheck"
      "statix"
      "stylua"
      "swiftformat"
      "tmux"
      "treefmt"
      "tree"
      "typos-cli"
      "typst"
      "typstyle"
      "uv"
      "vals"
      "watchman"
      "wget"
      "wireguard-tools"
      "yazi"
      "python-yq"
      "zoxide"
      "cf-terraforming"
      "flarectl"
      "opentofu"
      "terraform-docs"
    ];
    casks = [
      "firefox@developer-edition"
      "bitwarden"
      "coconutbattery"
      "amethyst"
      "hammerspoon"
      "whatsapp"
      "signal"
      "kitty"
      "mac-mouse-fix"
      "obsidian"
      # Greedy: Teams is auto_updates, which plain upgrade skips.
      {
        name = "microsoft-teams";
        greedy = true;
      }
      "session-manager-plugin"
    ];
    masApps = {
      "Microsoft Excel" = 462058435;
      "Microsoft Outlook" = 985367838;
      "Microsoft Word" = 462054704;
      "TaskForge - Obsidian Tasks" = 6744716215;
      WireGuard = 1451685025;
    };
  };
}
