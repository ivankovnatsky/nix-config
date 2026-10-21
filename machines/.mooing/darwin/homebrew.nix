{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      cleanup = "zap";
    };
    global.brewfile = true;
    brews = [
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
      "firefox@developer-edition"
      "bitwarden"
      "coconutbattery"
      "hammerspoon"
      "whatsapp"
      "signal"
      "kitty@nightly"
      # Macterm (thdxg/tap) was tried and dropped: cleaner than Muxy, but
      # doesn't restore sessions after an app restart. Muxy for now.
      "muxy-app/tap/muxy"
      "mac-mouse-fix"
      "obsidian"
      "microsoft-teams"
    ];
    masApps = {
      "Microsoft Excel" = 462058435;
      "Microsoft Word" = 462054704;
      "TaskForge - Obsidian Tasks" = 6744716215;
    };
  };
}
