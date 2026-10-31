{ config, ... }:

let
  storage = config.flags.externalStoragePath;
  dataDir = "${storage}/.jellyfin";
  configDir = "${dataDir}/config";
  cacheDir = "${dataDir}/cache";
  logDir = "${dataDir}/log";
  app = "/Applications/Jellyfin.app";
in
{
  local.launchd.services.jellyfin = {
    enable = true;
    waitForPath = storage;
    inherit dataDir;
    extraDirs = [
      configDir
      cacheDir
      logDir
      "${storage}/Media/Movies"
      "${storage}/Media/TV"
    ];
    # The cask keeps the web client in Resources, not next to the binary,
    # so without --webdir the server refuses to start.
    command = ''
      "${app}/Contents/MacOS/jellyfin" \
        --datadir ${dataDir} \
        --configdir ${configDir} \
        --cachedir ${cacheDir} \
        --logdir ${logDir} \
        --webdir "${app}/Contents/Resources/jellyfin-web" \
        --ffmpeg "${app}/Contents/MacOS/ffmpeg"
    '';
  };
}
