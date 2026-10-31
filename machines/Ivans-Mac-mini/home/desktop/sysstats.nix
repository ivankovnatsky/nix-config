{ config, lib, ... }:

let
  interval = 20;
  diskInterval = 600;
  # Points; negative moves the title down to line up with system menu extras.
  baselineOffset = -1;
  extDisk = dirOf config.flags.externalStoragePath;
in
{
  # Appended to home/hammerspoon's init.lua: CPU, memory, swap, disk and network.
  home.file.".hammerspoon/init.lua".text = lib.mkAfter ''
    ext.cache.sys = {
      menu = hs.menubar.new(true, "sysstats"),
      disk = "–",
      ext = "–",
      net = "↓– ↑–",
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
      ext.cache.sys.disk = volumePct("/")
      ext.cache.sys.ext = volumePct("${extDisk}")
    end

    function ext.app.updateSysStats()
      local s = ext.cache.sys
      local items = {
        { "🧠", cpuPct() }, { "🐏", memPct() }, { "🔄", swapPct() },
        { "💾", s.disk }, { "🗄️", s.ext }, { "🌐", netRates() },
      }
      local parts = {}
      for _, it in ipairs(items) do
        table.insert(parts, it[1] .. " " .. it[2])
      end
      s.menu:setTitle(hs.styledtext.new(table.concat(parts, "  "), {
        font = hs.styledtext.defaultFonts.menuBar,
        baselineOffset = ${toString baselineOffset},
      }))
    end

    ext.cache.sys.menu:setTooltip("CPU · Memory · Swap · Disk · ${extDisk} · Network")
    ext.app.updateSysDisks()
    ext.app.updateSysStats()
    ext.cache.sysTimer = hs.timer.doEvery(${toString interval}, ext.app.updateSysStats)
    ext.cache.sysDiskTimer = hs.timer.doEvery(${toString diskInterval}, ext.app.updateSysDisks)
  '';
}
