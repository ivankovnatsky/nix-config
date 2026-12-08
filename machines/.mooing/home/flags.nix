{ lib, ... }:
{
  flags = {
    # Overrides the "home" default from home/flags.nix.
    purpose = lib.mkForce "work";
    # Option + 3 in Hammerspoon; matches the darwin default browser.
    hotkeys.browser = lib.mkForce "Firefox Developer Edition";
    # Option + 4: Chrome, for the agents' Claude in Chrome tabs.
    hotkeys.shortcuts = lib.mkAfter [
      {
        key = "4";
        app = "Google Chrome";
      }
    ];
    preferHomebrew = true;
  };
}
