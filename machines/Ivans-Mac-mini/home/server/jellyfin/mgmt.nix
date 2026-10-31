{ config, ... }:

let
  storage = config.flags.externalStoragePath;
in
{
  sops.secrets.jellyfin-api-key = {
    key = "jellyfin/apiKey";
  };

  local.services.jellyfin-mgmt = {
    enable = true;
    baseUrl = "http://${config.inventory.machineLocalAddress}:8096";
    apiKeyFile = config.sops.secrets.jellyfin-api-key.path;
    # Becomes LocalNetworkAddresses, which Jellyfin treats as an allow-list:
    # a single IP would stop it listening on 127.0.0.1 (baseUrl above).
    bindAddress = config.inventory.machineBindAddress;

    libraries = [
      {
        name = "Movies";
        type = "movies";
        paths = [ "${storage}/Media/Movies" ];
        enableRealtimeMonitor = true;
        automaticRefreshIntervalDays = 7;
      }
      {
        name = "Shows";
        type = "tvshows";
        paths = [ "${storage}/Media/TV" ];
        enableRealtimeMonitor = true;
        automaticRefreshIntervalDays = 7;
      }
    ];
  };
}
