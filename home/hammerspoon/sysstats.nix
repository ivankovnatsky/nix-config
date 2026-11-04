{ config, lib, ... }:

let
  interval = 20;
  diskInterval = 600;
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

  # Appended to home/hammerspoon's init.lua; needs ./menubar.nix.
  config.home.file.".hammerspoon/init.lua".text = lib.mkAfter ''
    ext.cache.sys = {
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
        return (string.format("%.2fGB", bytes / 2^30):gsub("%.", ","))
      end
      local cached = (v.fileBackedPages + v.pagesPurgeable) * v.pageSize
      local used = v.memSize - cached
      local swap = tonumber(hs.execute("/usr/sbin/sysctl -n vm.swapusage"):match("used = ([%d.]+)M"))
      return "Physical " .. gb(v.memSize)
        .. " Used " .. gb(used)
        .. " Cached " .. gb(cached)
        .. " Swap " .. (swap and gb(swap * 2^20) or "–")
    end

    function ext.app.updateSysDisks()
      local s = ext.cache.sys
      s.disk = volumePct("/")
      for i, d in ipairs(s.extraDisks) do
        s.extra[i] = volumePct(d.path)
      end
    end

    function ext.app.updateSysStats()
      local s = ext.cache.sys
      -- Nerd Font: oct-cpu, fa-memory, md-harddisk.
      local items = {
        { "\u{F4BC}", cpuPct() }, { "\u{EFC5}", memStats() }, { "\u{F02CA}", s.disk },
      }
      local tips = { "CPU", "Memory", "Disk" }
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

    ext.app.barOnClick(ext.app.updateSysStats)
    ext.app.updateSysDisks()
    ext.app.updateSysStats()
    ext.cache.sysTimer = hs.timer.doEvery(${toString interval}, ext.app.updateSysStats)
    ext.cache.sysDiskTimer = hs.timer.doEvery(${toString diskInterval}, ext.app.updateSysDisks)
  '';
}
