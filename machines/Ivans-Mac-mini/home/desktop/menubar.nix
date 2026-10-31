{ lib, ... }:

let
  url = "http://127.0.0.1:8787/soc";
  interval = 60;
in
{
  # Appended to home/hammerspoon's init.lua: custom menu bar items.
  # Anker: primary device's battery SOC from anker-monitor serve.
  home.file.".hammerspoon/init.lua".text = lib.mkAfter ''
    ext.cache.ankerMenu = hs.menubar.new(true, "anker-soc")
    ext.cache.ankerMenu:setTitle("⚡…")

    function ext.app.updateAnkerSoc()
      hs.http.asyncGet("${url}", nil, function(status, body)
        local menu = ext.cache.ankerMenu
        if status ~= 200 then
          menu:setTitle("⚡?")
          menu:setTooltip("anker-monitor unreachable (HTTP " .. tostring(status) .. ")")
          return
        end
        local ok, data = pcall(hs.json.decode, body)
        local dev = nil
        if ok and type(data) == "table" then
          if data.soc ~= nil then
            dev = data
          else
            for _, d in ipairs(data) do
              if d.primary then
                dev = d
                break
              end
            end
          end
        end
        if not dev or dev.soc == nil then
          menu:setTitle("⚡?")
          menu:setTooltip("no primary device reading")
          return
        end
        local mark = dev.charging and "⚡" or "🔋"
        local title = string.format("%s%d%%", mark, math.floor(dev.soc))
        if dev.stale then
          title = title .. "*"
        end
        menu:setTitle(title)
        menu:setTooltip(string.format("%s · %s%s", dev.name or "Anker", dev.ts or "",
          dev.stale and " (stale)" or ""))
      end)
    end

    ext.cache.ankerMenu:setClickCallback(ext.app.updateAnkerSoc)
    ext.cache.ankerTimer = hs.timer.doEvery(${toString interval}, ext.app.updateAnkerSoc)
    ext.app.updateAnkerSoc()
  '';
}
