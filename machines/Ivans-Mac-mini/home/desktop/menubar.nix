{ lib, ... }:

let
  url = "http://127.0.0.1:8787/soc";
  interval = 60;
  # Points; negative moves the title down to line up with system menu extras.
  baselineOffset = -1;
  lowSoc = 20;
in
{
  # Appended to home/hammerspoon's init.lua: custom menu bar items.
  # Battery: primary device's SOC and output/input watts from battery-monitoring serve.
  home.file.".hammerspoon/init.lua".text = lib.mkAfter ''
    function ext.utils.menuTitle(text)
      return hs.styledtext.new(text, {
        font = hs.styledtext.defaultFonts.menuBar,
        baselineOffset = ${toString baselineOffset},
      })
    end

    ext.cache.batteryMenu = hs.menubar.new(true, "battery-soc")
    ext.cache.batteryMenu:setTitle(ext.utils.menuTitle("🔋…"))

    function ext.app.updateBatterySoc()
      hs.http.asyncGet("${url}", nil, function(status, body)
        local menu = ext.cache.batteryMenu
        if status ~= 200 then
          menu:setTitle(ext.utils.menuTitle("🔋?"))
          menu:setTooltip("battery-monitoring unreachable (HTTP " .. tostring(status) .. ")")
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
          menu:setTitle(ext.utils.menuTitle("🔋?"))
          menu:setTooltip("no primary device reading")
          return
        end
        local st = type(dev.status) == "table" and dev.status or {}
        local outW = tonumber(st.output_power_total) or tonumber(dev.ac_w) or 0
        local inW = (tonumber(st.ac_input_power_total) or tonumber(dev.ac_in_w) or 0)
          + (tonumber(st.dc_input_power_total) or 0)
        local batt = dev.soc <= ${toString lowSoc} and "🪫" or "🔋"
        local title = string.format("⚡+%dW %s%d%% \u{2B06}\u{FE0E} -%dW",
          math.floor(inW + 0.5), batt, math.floor(dev.soc), math.floor(outW + 0.5))
        if dev.stale then
          title = title .. "*"
        end
        menu:setTitle(ext.utils.menuTitle(title))
        menu:setTooltip(string.format("%s · %s%s", dev.name or "Battery", dev.ts or "",
          dev.stale and " (stale)" or ""))
      end)
    end

    ext.cache.batteryMenu:setClickCallback(ext.app.updateBatterySoc)
    ext.cache.batteryTimer = hs.timer.doEvery(${toString interval}, ext.app.updateBatterySoc)
    ext.app.updateBatterySoc()
  '';
}
