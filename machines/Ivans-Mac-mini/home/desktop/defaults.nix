{ lib, ... }:

{
  # tools-config writes these domains; the modules setting them also own files.
  targets.darwin.defaults = {
    "com.amethyst.Amethyst" = lib.mkForce { };
    "org.hammerspoon.Hammerspoon" = lib.mkForce { };
    "org.mozilla.firefox.plist" = lib.mkForce { };
  };
}
