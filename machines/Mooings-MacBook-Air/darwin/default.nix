{
  imports = [
    ../../../darwin/battery.nix
    ../../../darwin/chrome.nix
    ../../../darwin/darwin.nix
    ../../../darwin/default-browser.nix
    ../../../darwin/defaults.nix
    ../../../darwin/flags.nix
    ../../../darwin/fonts.nix
    ../../../darwin/git.nix
    # ../../../darwin/homebrew.nix
    ../../../darwin/homebrew-shellenv.nix
    ../../../darwin/init.nix
    ../../../darwin/nix.nix
    ../../../darwin/no-dock-restart.nix
    ../../../darwin/screenshots.nix
    ../../../darwin/security.nix
    ../../../darwin/shell.nix
    ../../../darwin/system.nix
    ../../../darwin/users.nix
    ../../../modules/darwin/launchd
    ../../../modules/flags
    ../../../modules/inventory
    ../../../system/documentation.nix
    ../../../system/time.nix
    ../../.mooing/darwin/aws-sso.nix
    ../../.mooing/darwin/dns.nix
    ../../.mooing/darwin/firefox-policies.nix
    ../../.mooing/darwin/git-identity.nix
    ../../.mooing/darwin/hotspot.nix
    ../../.mooing/darwin/nextdns
    ../../.mooing/darwin/outlook.nix
    ../../.mooing/darwin/rbw.nix
    ../../.mooing/darwin/siri.nix
    ./users.nix
  ];

  # Trial: Chrome as the default browser; drop this line to go back to Firefox.
  flags.defaultBrowser = "chrome";
}
