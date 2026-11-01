{ lib, ... }:

let
  url = "http://127.0.0.1:8787/soc";
  interval = 60;
  # Points; negative moves the title down to line up with system menu extras.
  baselineOffset = -1;
  lowSoc = 20;
in
{
  home.file.".hammerspoon/init.lua".text = lib.mkMerge [
    # One shared menu bar item; widgets add segments via ext.app.barSet so they
    # always sit together. Ordered before the widgets' mkAfter blocks.
    (lib.mkOrder 1400 ''
      function ext.utils.menuTitle(text)
        return hs.styledtext.new(text, {
          font = hs.styledtext.defaultFonts.menuBar,
          baselineOffset = ${toString baselineOffset},
        })
      end

      ext.cache.bar = { menu = hs.menubar.new(true, "hammerspoon"), seg = {}, refresh = {} }

      function ext.app.barSet(name, order, title, tooltip)
        local b = ext.cache.bar
        b.seg[name] = { order = order, title = title, tip = tooltip }
        local list = {}
        for _, v in pairs(b.seg) do
          table.insert(list, v)
        end
        table.sort(list, function(x, y) return x.order < y.order end)
        local titles, tips = {}, {}
        for _, v in ipairs(list) do
          table.insert(titles, v.title)
          if v.tip then
            table.insert(tips, v.tip)
          end
        end
        b.menu:setTitle(ext.utils.menuTitle(table.concat(titles, "   ")))
        b.menu:setTooltip(table.concat(tips, "\n"))
      end

      function ext.app.barOnClick(fn)
        table.insert(ext.cache.bar.refresh, fn)
      end

      ext.cache.bar.menu:setClickCallback(function()
        for _, fn in ipairs(ext.cache.bar.refresh) do
          fn()
        end
      end)
    '')

    # Battery: primary device's SOC and output/input watts from battery-monitoring serve.
    (lib.mkAfter ''
      ext.app.barSet("battery", 10, "🔋…")

      function ext.app.updateBatterySoc()
        hs.http.asyncGet("${url}", nil, function(status, body)
          if status ~= 200 then
            ext.app.barSet("battery", 10, "🔋?",
              "battery-monitoring unreachable (HTTP " .. tostring(status) .. ")")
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
            ext.app.barSet("battery", 10, "🔋?", "no primary device reading")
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
          ext.app.barSet("battery", 10, title, string.format("%s · %s%s",
            dev.name or "Battery", dev.ts or "", dev.stale and " (stale)" or ""))
        end)
      end

      ext.app.barOnClick(ext.app.updateBatterySoc)
      ext.cache.batteryTimer = hs.timer.doEvery(${toString interval}, ext.app.updateBatterySoc)
      ext.app.updateBatterySoc()
    '')
  ];
}
