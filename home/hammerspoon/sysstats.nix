{ config, lib, ... }:

let
  interval = 20;
  diskInterval = 600;
  macmon = "/opt/homebrew/bin/macmon";
  inherit (config.local.hammerspoon.sysstats) extraDisks;
in
{
  # Volumes shown after the root disk, e.g. an external drive.
  options.local.hammerspoon.sysstats.extraDisks = lib.mkOption {
    type = lib.types.listOf (
      lib.types.submodule {
        options = {
          icon = lib.mkOption { type = lib.types.str; };
          path = lib.mkOption { type = lib.types.str; };
        };
      }
    );
    default = [ ];
  };

  # Appended to home/hammerspoon's init.lua; needs ./menubar.nix and the
  # macmon brew for temperature.
  config.home.file.".hammerspoon/init.lua".text = lib.mkAfter ''
    ext.cache.sys = {
      cpu = "–",
      mem = "–",
      temp = "–",
      disk = "–",
      extra = {},
      extraDisks = {
        ${lib.concatMapStringsSep ",\n        " (
          d: ''{ icon = "${d.icon}", path = "${d.path}" }''
        ) extraDisks}
      },
    }

    local function pct(x)
      return math.floor(x + 0.5) .. "%"
    end

    local function volumePct(path)
      local v = hs.fs.volume.allVolumes()[path]
      if not v or not v.NSURLVolumeTotalCapacityKey or v.NSURLVolumeTotalCapacityKey == 0 then
        return "–"
      end
      local total = v.NSURLVolumeTotalCapacityKey
      return pct((total - (v.NSURLVolumeAvailableCapacityKey or 0)) / total * 100)
    end

    local function cpuPct()
      local t = hs.host.cpuUsageTicks().overall
      local busy = t.user + t.system + t.nice
      local all = busy + t.idle
      local prev = ext.cache.sys.cpuPrev
      ext.cache.sys.cpuPrev = { busy = busy, all = all }
      if not prev or all == prev.all then
        return "–"
      end
      return pct((busy - prev.busy) / (all - prev.all) * 100)
    end

    -- Activity Monitor's Physical Memory, Memory Used, Cached Files, Swap Used.
    local function memStats()
      local v = hs.host.vmStat()
      local function gb(bytes)
        return string.format("%.1fGB", bytes / 2^30)
      end
      local cached = (v.fileBackedPages + v.pagesPurgeable) * v.pageSize
      local free = (v.pagesFree + v.pagesSpeculative) * v.pageSize
      local used = v.memSize - cached - free
      local swap = tonumber(hs.execute("/usr/sbin/sysctl -n vm.swapusage"):match("used = ([%d.]+)M"))
      return table.concat({ gb(v.memSize), gb(used), gb(cached), swap and gb(swap * 2^20) or "–" }, ", ")
    end

    function ext.app.updateSysDisks()
      local s = ext.cache.sys
      s.disk = volumePct("/")
      for i, d in ipairs(s.extraDisks) do
        s.extra[i] = volumePct(d.path)
      end
    end

    local function renderSysStats()
      local s = ext.cache.sys
      -- Nerd Font: oct-cpu, fa-thermometer_half, fa-memory, md-harddisk.
      local items = {
        { "\u{F4BC}", s.cpu }, { "\u{F2C9}", s.temp }, { "\u{EFC5}", s.mem }, { "\u{F02CA}", s.disk },
      }
      local tips = { "CPU", "Temp (max of CPU/GPU)", "Memory", "Disk" }
      for i, d in ipairs(s.extraDisks) do
        table.insert(items, { d.icon, s.extra[i] or "–" })
        table.insert(tips, d.path)
      end
      local parts = {}
      for _, it in ipairs(items) do
        table.insert(parts, it[1] .. " " .. it[2])
      end
      ext.app.barSet("sysstats", 20, table.concat(parts, "  "), table.concat(tips, " · "))
    end

    -- macmon samples for ~0.5s, so run it async and re-render on exit.
    local function updateTemp()
      local s = ext.cache.sys
      if s.tempTask and s.tempTask:isRunning() then
        return
      end
      s.tempTask = hs.task.new("${macmon}", function(code, out)
        local ok, data = pcall(hs.json.decode, out or "")
        local temps = code == 0 and ok and type(data) == "table" and type(data.temp) == "table" and data.temp or {}
        local t
        for _, v in ipairs({ temps.cpu_temp_avg, temps.gpu_temp_avg }) do
          if type(v) == "number" and (not t or v > t) then
            t = v
          end
        end
        s.temp = t and (math.floor(t + 0.5) .. "°C") or "–"
        renderSysStats()
      end, { "pipe", "-s", "1", "-i", "500" })
      if not (s.tempTask and s.tempTask:start()) then
        s.temp = "–"
      end
    end

    function ext.app.updateSysStats()
      local s = ext.cache.sys
      s.cpu = cpuPct()
      s.mem = memStats()
      renderSysStats()
      updateTemp()
    end

    ext.app.barOnClick(ext.app.updateSysStats)
    ext.app.updateSysDisks()
    ext.app.updateSysStats()
    ext.cache.sysTimer = hs.timer.doEvery(${toString interval}, ext.app.updateSysStats)
    ext.cache.sysDiskTimer = hs.timer.doEvery(${toString diskInterval}, ext.app.updateSysDisks)
  '';
}
