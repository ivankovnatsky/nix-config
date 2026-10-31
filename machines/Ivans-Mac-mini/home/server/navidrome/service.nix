{
  config,
  ...
}:

let
  storage = config.flags.externalStoragePath;
  dataDir = "${storage}/.navidrome";
  musicDir = "${storage}/Music";
in
{
  sops.secrets.lastFm-api-key = {
    key = "lastFm/apiKey";
  };

  sops.secrets.lastFm-secret = {
    key = "lastFm/secret";
  };

  local.launchd.services.navidrome = {
    enable = true;
    waitForPath = storage;
    waitForSecrets = true;
    inherit dataDir;
    extraDirs = [
      musicDir
    ];
    preStart = ''
      export ND_LASTFM_APIKEY=$(cat ${config.sops.secrets.lastFm-api-key.path})
      export ND_LASTFM_SECRET=$(cat ${config.sops.secrets.lastFm-secret.path})
    '';
    command = ''
      /opt/homebrew/bin/navidrome \
        --datafolder "${dataDir}" \
        --musicfolder "${musicDir}" \
        --address ${config.inventory.machineBindAddress} \
        --port 4533
    '';
    environment = {
      ND_ENABLETRANSCODINGCONFIG = "true";
      # launchd PATH has no /opt/homebrew/bin.
      ND_FFMPEGPATH = "/opt/homebrew/bin/ffmpeg";
      ND_SCANNER_SCHEDULE = "@every 15m";
    };
  };
}
