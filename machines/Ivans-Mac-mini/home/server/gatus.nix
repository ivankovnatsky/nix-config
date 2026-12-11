{ config, pkgs, ... }:

# Gatus health dashboard for the homelab.
# Groups: `mini` for services hosted here, `a3` for services still on a3,
# `local-domain` for the external-domain probe; moving a service to mini
# means moving its entry between groups.
#
# mini probes use loopback: miniIp vanishes from the interface when the LAN
# link drops, failing every mini check at once. Probes to a3Ip cross the LAN
# and pass the macOS Local Network privacy gate without a manual grant.

let
  inherit (config.inventory) a3Ip;
  lo = "127.0.0.1";
  dataDir = "${config.flags.externalStoragePath}/.gatus";
  port = 8086;

  mkHttp = group: alerts: name: url: {
    inherit
      name
      url
      group
      alerts
      ;
    interval = "60s";
    conditions = [ "[STATUS] == 200" ];
  };

  mkTcp = group: alerts: name: hostPort: {
    inherit name group alerts;
    url = "tcp://${hostPort}";
    interval = "60s";
    conditions = [ "[CONNECTED] == true" ];
  };

  mkDns = group: alerts: name: server: {
    inherit
      name
      group
      alerts
      ;
    url = server;
    dns = {
      query-name = "example.com";
      query-type = "A";
    };
    interval = "60s";
    conditions = [ "[DNS_RCODE] == NOERROR" ];
  };

  discord = [ { type = "discord"; } ];

  miniHttp = mkHttp "mini" discord;
  miniTcp = mkTcp "mini" discord;
  miniDns = mkDns "mini" discord;

  # a3 is powered off deliberately for migration steps, so no alerts there.
  a3Http = mkHttp "a3" [ ];
  a3Tcp = mkTcp "a3" [ ];
  a3Dns = mkDns "a3" [ ];

  settings = {
    # TODO: decide whether the dashboard needs auth (security.basic/oidc);
    # it is open on :8086 and via Caddy, unlike Kuma which had a login.
    web = {
      address = config.inventory.machineBindAddress;
      inherit port;
    };

    storage = {
      type = "sqlite";
      path = "${dataDir}/data.db";
      caching = true;
    };

    ui = {
      title = "mini | Gatus";
      header = "mini";
      dashboard-heading = "mini";
      dashboard-subheading = "Homelab services, grouped by host";
      default-sort-by = "group";
    };

    alerting.discord = {
      webhook-url = config.sops.placeholder.discord-webhook-notifications;
      default-alert = {
        enabled = true;
        failure-threshold = 3;
        success-threshold = 2;
        send-on-resolved = true;
      };
    };

    endpoints = [
      {
        name = "external-domain";
        group = "local-domain";
        url = "https://forgejo.${config.sops.placeholder.external-domain}";
        interval = "60s";
        conditions = [
          "[STATUS] == 200"
          "[CERTIFICATE_EXPIRATION] > 72h"
        ];
        alerts = discord;
      }
      {
        name = "battery-dashboard";
        group = "local-domain";
        url = "https://battery.${config.sops.placeholder.external-domain}/";
        interval = "60s";
        conditions = [
          "[STATUS] == 200"
          "[BODY] == pat(*<title>Battery Monitoring</title>*)"
        ];
        alerts = discord;
      }

      # ---- mini-hosted ----
      (miniTcp "caddy-http" "${lo}:80")
      (miniTcp "caddy-https" "${lo}:443")
      (miniDns "dnsmasq" lo)
      (miniTcp "stubby" "${lo}:5453")
      (miniTcp "ssh" "${lo}:22")
      (miniHttp "forgejo" "http://${lo}:3300")
      (miniTcp "forgejo-ssh" "${lo}:2222")
      (miniHttp "syncthing" "http://${lo}:8384")
      (miniHttp "stash" "http://${lo}:9999")
      (miniHttp "battery-monitoring" "http://${lo}:8787/soc")
      (miniTcp "beszel-agent" "${lo}:45876")
      (miniHttp "beszel-hub" "http://${lo}:8090")
      (miniHttp "podservice" "http://${lo}:8083")
      (miniHttp "mailpit" "http://${lo}:8025/readyz")
      (miniTcp "mailpit-smtp" "${lo}:25")
      (miniTcp "rabbitmq" "127.0.0.1:5672")
      (miniHttp "jellyfin" "http://${lo}:8096")
      (miniHttp "navidrome" "http://${lo}:4533")
      (miniHttp "prowlarr" "http://${lo}:9696")
      (miniHttp "radarr" "http://${lo}:7878")
      (miniHttp "sonarr" "http://${lo}:8989")
      ((miniHttp "transmission" "http://${lo}:9091") // { conditions = [ "[STATUS] == 401" ]; })
      ((miniHttp "miniserve" "http://${lo}:8080") // { conditions = [ "[STATUS] == 401" ]; })

      # ---- a3-hosted ----
      (a3Tcp "beszel-agent" "${a3Ip}:45876")
      (a3Tcp "caddy-http" "${a3Ip}:80")
      (a3Tcp "caddy-https" "${a3Ip}:443")
      (a3Dns "dnsmasq" a3Ip)
      (a3Tcp "stubby" "${a3Ip}:5453")
      (a3Http "immich" "http://${a3Ip}:2283")
      (a3Http "ollama" "http://${a3Ip}:11434")
      (a3Http "open-webui" "http://${a3Ip}:8091")
      (a3Http "syncthing" "http://${a3Ip}:8384")
    ];
  };
in
{
  sops.secrets.discord-webhook-notifications = {
    key = "discord/webhooks/notifications";
  };

  # JSON is valid YAML; rendered by sops-nix so secrets stay out of the store.
  sops.templates."gatus-config.yaml".content = builtins.toJSON settings;

  local.launchd.services.gatus = {
    enable = true;
    waitForPath = config.flags.externalStoragePath;
    waitForSecrets = true;
    inherit dataDir;
    environment = {
      GATUS_CONFIG_PATH = config.sops.templates."gatus-config.yaml".path;
    };
    command = "${pkgs.gatus}/bin/gatus";
  };
}
