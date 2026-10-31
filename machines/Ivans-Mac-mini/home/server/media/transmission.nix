{
  config,
  pkgs,
  ...
}:

let
  storage = config.flags.externalStoragePath;
  dataDir = "${storage}/.transmission";
  downloadsDir = "${storage}/Media/Downloads";
  incompleteDir = "${downloadsDir}/.incomplete";
  watchDir = "${downloadsDir}/Watchdir";

  settingsTemplate = pkgs.writeText "transmission-settings-template.json" (
    builtins.toJSON {
      rpc-enabled = true;
      rpc-bind-address = config.inventory.machineBindAddress;
      rpc-port = 9091;
      rpc-host-whitelist-enabled = false;
      rpc-authentication-required = true;
      rpc-username = "@TRANSMISSION_USERNAME@";
      rpc-password = "@TRANSMISSION_PASSWORD@";
      rpc-whitelist-enabled = false;
      rpc-whitelist = "192.168.*.*";

      download-dir = downloadsDir;
      incomplete-dir = incompleteDir;
      incomplete-dir-enabled = true;
      watch-dir = watchDir;
      watch-dir-enabled = true;

      bind-address-ipv4 = config.inventory.machineBindAddress;
      peer-port = 51413;
      peer-port-random-on-start = false;
      port-forwarding-enabled = false;

      umask = 2;
      message-level = 2;
      cache-size-mb = 4;
      queue-stalled-enabled = true;
      queue-stalled-minutes = 30;

      ratio-limit-enabled = false;
      seed-time-limit-enabled = false;
      idle-seeding-limit-enabled = false;
      script-torrent-done-enabled = false;

      speed-limit-down = 0;
      speed-limit-down-enabled = false;
      speed-limit-up = 0;
      speed-limit-up-enabled = false;

      encryption = 1;
      utp-enabled = true;
      dht-enabled = true;
      pex-enabled = true;
      lpd-enabled = false;
    }
  );
in
{
  sops.secrets.transmission-username = {
    key = "transmission/username";
  };

  sops.secrets.transmission-password = {
    key = "transmission/password";
  };

  local.launchd.services.transmission = {
    enable = true;
    waitForPath = storage;
    waitForSecrets = true;
    inherit dataDir;
    extraDirs = [
      downloadsDir
      incompleteDir
      watchDir
    ];
    preStart = ''
      TRANSMISSION_USERNAME=$(cat ${config.sops.secrets.transmission-username.path})
      TRANSMISSION_PASSWORD=$(cat ${config.sops.secrets.transmission-password.path})
      ${pkgs.gnused}/bin/sed \
        -e "s|@TRANSMISSION_USERNAME@|$TRANSMISSION_USERNAME|g" \
        -e "s|@TRANSMISSION_PASSWORD@|$TRANSMISSION_PASSWORD|g" \
        ${settingsTemplate} > ${dataDir}/settings.json
      chmod 600 ${dataDir}/settings.json
    '';
    command = ''
      ${pkgs.transmission_4}/bin/transmission-daemon \
        --foreground \
        --config-dir ${dataDir} \
        --logfile ${dataDir}/transmission.log
    '';
  };
}
