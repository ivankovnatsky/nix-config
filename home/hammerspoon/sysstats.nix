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

    local function rate(bps)
      if bps >= 1e6 then
        return string.format("%.1fM", bps / 1e6)
      elseif bps >= 1e3 then
        return string.format("%dK", math.floor(bps / 1e3 + 0.5))
      end
      return string.format("%dB", math.floor(bps + 0.5))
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

    -- Approximates Activity Monitor's "Memory Used": app + wired + compressed.
    local function memPct()
      local v = hs.host.vmStat()
      local app = (v.anonymousPages or v.pagesActive or 0) - (v.purgeablePages or 0)
      local used = (app + (v.pagesWiredDown or 0) + (v.pagesUsedByVMCompressor or 0)) * v.pageSize
      return pct(used / v.memSize * 100)
    end

    local function swapPct()
      local out = hs.execute("/usr/sbin/sysctl -n vm.swapusage")
      local total = tonumber(out:match("total = ([%d.]+)M"))
      local used = tonumber(out:match("used = ([%d.]+)M"))
      if not total or not used then
        return "–"
      end
      return pct(total > 0 and used / total * 100 or 0)
    end

    local function netRates()
      local iface = hs.network.primaryInterfaces()
      if not iface then
        ext.cache.sys.netPrev = nil
        return "↓– ↑–"
      end
      local out = hs.execute("/usr/sbin/netstat -ibn -I " .. iface)
      local rx, tx
      for line in out:gmatch("[^\n]+") do
        if line:find("<Link#") then
          local cols = {}
          for c in line:gmatch("%S+") do
            table.insert(cols, c)
          end
          -- Name Mtu Network Address Ipkts Ierrs Ibytes Opkts Oerrs Obytes Coll
          rx, tx = tonumber(cols[7]), tonumber(cols[10])
          break
        end
      end
      if not rx or not tx then
        return "↓– ↑–"
      end
      local now = hs.timer.secondsSinceEpoch()
      local prev = ext.cache.sys.netPrev
      ext.cache.sys.netPrev = { rx = rx, tx = tx, t = now, iface = iface }
      if not prev or prev.iface ~= iface or now <= prev.t then
        return "↓– ↑–"
      end
      local dt = now - prev.t
      return "↓" .. rate(math.max(rx - prev.rx, 0) / dt) .. " ↑" .. rate(math.max(tx - prev.tx, 0) / dt)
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
      -- Nerd Font: oct-cpu, fa-memory, md-file_swap, md-harddisk, md-web.
      local items = {
        { "\u{F4BC}", cpuPct() }, { "\u{EFC5}", memPct() },
        { "\u{F0FB4}", swapPct() }, { "\u{F02CA}", s.disk },
      }
      local tips = { "CPU", "Memory", "Swap", "Disk" }
      for i, d in ipairs(s.extraDisks) do
        table.insert(items, { d.icon, s.extra[i] or "–" })
        table.insert(tips, d.path)
      end
      table.insert(items, { "\u{F059F}", netRates() })
      table.insert(tips, "Network")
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
