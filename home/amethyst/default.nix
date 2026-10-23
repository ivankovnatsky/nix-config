{ lib, ... }:

let
  configFile = ./amethyst.yml;
in
{
  home.file.".config/amethyst/amethyst.yml".source = configFile;

  # Appended to home/hammerspoon's init.lua: quit Amethyst while an external
  # display is connected, start it again when only the built-in one is left.
  home.file.".hammerspoon/init.lua".text = lib.mkAfter ''
    function ext.utils.hasExternalScreen()
      for _, screen in ipairs(hs.screen.allScreens()) do
        if not (screen:name() or ""):match("^Built%-in") then
          return true
        end
      end
      return false
    end

    function ext.app.syncAmethyst()
      local amethyst = hs.application.get("com.amethyst.Amethyst")
      if ext.utils.hasExternalScreen() then
        if amethyst then
          amethyst:kill()
        end
      elseif not amethyst then
        hs.application.launchOrFocusByBundleID("com.amethyst.Amethyst")
      end
    end

    ext.watchers.amethystScreens = hs.screen.watcher.new(ext.app.syncAmethyst):start()
    ext.app.syncAmethyst()
  '';

  home.activation.amethystRestart = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    HASH_FILE="''${XDG_STATE_HOME:-$HOME/.local/state}/amethyst-config-hash"
    CURRENT_HASH=$(/usr/bin/shasum -a 256 ${configFile} | /usr/bin/cut -d' ' -f1)
    STORED_HASH=$(/bin/cat "$HASH_FILE" 2>/dev/null || echo "")
    if [ "$CURRENT_HASH" != "$STORED_HASH" ]; then
      # Terminate via NSRunningApplication: `settings windows restart` sends a
      # Cmd+Q keystroke, which can land on another app or the system.
      /usr/bin/osascript -l JavaScript \
        -e 'ObjC.import("AppKit")' \
        -e 'var apps = $.NSRunningApplication.runningApplicationsWithBundleIdentifier("com.amethyst.Amethyst")' \
        -e 'for (var i = 0; i < apps.count; i++) apps.objectAtIndex(i).terminate' \
        >/dev/null || true
      for _ in 1 2 3 4 5 6 7 8 9 10; do
        /usr/bin/pgrep -xq Amethyst || break
        /bin/sleep 0.5
      done
      /usr/bin/open -b com.amethyst.Amethyst || true
      echo "$CURRENT_HASH" > "$HASH_FILE"
    fi
  '';
}
