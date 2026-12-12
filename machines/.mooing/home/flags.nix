{ lib, ... }:
{
  flags = {
    # Overrides the "home" default from home/flags.nix.
    purpose = lib.mkForce "work";
    # Option + 3 in Hammerspoon; matches the darwin default browser.
    hotkeys.browser = lib.mkForce "Google Chrome";
    # Option + 4: Firefox.
    hotkeys.shortcuts = lib.mkAfter [
      {
        key = "4";
        app = "Firefox Developer Edition";
      }
    ];
    preferHomebrew = true;
    packagesFromTools = true;
  };
}
