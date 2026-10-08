{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      cleanup = "zap";
    };
    global.brewfile = true;
    brews = [
      "direnv"
      "displayplacer"
      "mpv"
      # Since nix places it's new installs under newly generated nix store
      # path, we can't relay on nixpkgs pam-reattach, because after nixpkgs
      # upgrades PAM auth is broken for a common user. To fix it we need to
      # enable root user and edit /private/etc/pam.d/sudo to unblock auth.
      "pam-reattach"
      "rclone"
      "zapp"
    ];
    casks = [
      "ungoogled-chromium"
      "firefox@developer-edition"
      "bitwarden"
      "coconutbattery"
      "hammerspoon"
      "whatsapp"
      "kitty@nightly"
      "mac-mouse-fix"
      "obsidian"
      "microsoft-teams"
    ];
    masApps = {
    };
  };
}
