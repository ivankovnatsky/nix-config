{ lib, ... }:
{
  flags = {
    # Overrides the "home" default from home/flags.nix.
    purpose = lib.mkForce "work";
    # Option + 3 in Hammerspoon; matches the darwin default browser.
    hotkeys.browser = lib.mkForce "Firefox Developer Edition";
    # Option + 2 in Hammerspoon.
    hotkeys.terminal = lib.mkForce "Muxy";
    preferHomebrew = true;
  };
}
