{ lib, ... }:

let
  configFile = ./amethyst.yml;
  # Seconds to wait after the last display change before acting on it.
  screenSettleDelay = 5;
in
{
  home.file.".config/amethyst/amethyst.yml".source = configFile;

  # Appended to home/hammerspoon's init.lua: quit Amethyst while an external
  # display is connected, restart it when only the built-in one is left (a
  # running instance keeps the old screen layout and stops tiling).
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
      local bundleID = "com.amethyst.Amethyst"
      local amethyst = hs.application.get(bundleID)
      local external = ext.utils.hasExternalScreen()
      local launch = function()
        hs.application.launchOrFocusByBundleID(bundleID)
      end
      if external then
        if amethyst then
          amethyst:kill()
        end
      elseif amethyst and ext.cache.amethystHadExternal then
        amethyst:kill()
        ext.cache.amethystRelaunchTimer = hs.timer.waitUntil(function()
          return hs.application.get(bundleID) == nil
        end, launch, 0.5)
      elseif not amethyst then
        launch()
      end
      ext.cache.amethystHadExternal = external
    end

    -- The watcher fires several times while displays change; act once they settle.
    ext.watchers.amethystScreens = hs.screen.watcher.new(function()
      if ext.cache.amethystSyncTimer then
        ext.cache.amethystSyncTimer:stop()
      end
      ext.cache.amethystSyncTimer = hs.timer.doAfter(${toString screenSettleDelay}, ext.app.syncAmethyst)
    end):start()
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
