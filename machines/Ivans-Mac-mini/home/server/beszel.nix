{
  config,
  osConfig,
  pkgs,
  ...
}:

# Systems are managed by beszel-mgmt through the API. A config.yml in dataDir
# would make the hub prune every system not listed in it, so keep none there.

let
  inherit (config.inventory) a3Ip;
  dataDir = "${config.flags.externalStoragePath}/.beszel-hub";
in
{
  local.launchd.services.beszel-hub = {
    enable = true;
    waitForPath = config.flags.externalStoragePath;
    inherit dataDir;
    command = "${pkgs.beszel}/bin/beszel-hub serve --http ${config.inventory.machineBindAddress}:8090 --dir ${dataDir}";
  };

  sops.secrets.beszel-email = {
    key = "beszel/email";
  };

  sops.secrets.beszel-password = {
    key = "beszel/password";
  };

  sops.secrets.discord-webhook-beszel = {
    key = "discord/webhooks/monitoringBeszel";
  };

  local.services.beszel-mgmt = {
    enable = true;
    externalDomainFile = config.sops.secrets.external-domain.path;
    # Default chart range; 1h is broken upstream (charts never load):
    # https://github.com/henrygd/beszel/issues/2104
    userSettings.chartTime = "12h";
    systems = [
      {
        name = osConfig.networking.hostName;
        host = "127.0.0.1";
        port = "45876";
      }
      {
        name = "a3";
        host = a3Ip;
        port = "45876";
      }
    ];
  };
}
