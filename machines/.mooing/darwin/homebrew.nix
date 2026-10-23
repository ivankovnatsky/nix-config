{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      # Cleanup runs after install, so swapping a cask for one it conflicts
      # with (e.g. kitty@nightly -> kitty) fails the rebuild. Run
      # `brew uninstall --cask <old>` by hand first.
      cleanup = "zap";
    };
    global.brewfile = true;
    brews = [
      "displayplacer"
      "gcx"
      "mpv"
      "openclaw/tap/peekaboo"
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
      "amethyst"
      "hammerspoon"
      "whatsapp"
      "signal"
      "kitty"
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
