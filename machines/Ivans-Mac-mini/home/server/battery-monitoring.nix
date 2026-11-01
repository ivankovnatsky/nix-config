{ config, pkgs, ... }:

# mini is the always-on host, so it runs both the serve reporter (the only
# process holding Anker cloud creds) and its own check against localhost.
# Shutdown uses turnoff (osascript System Events) -- no sudo/root, works for the
# logged-in GUI user. NOTE: the launchd agent needs Automation (TCC) permission
# to control System Events; the first real shutdown may prompt/deny until granted.

let
  checkCmd = pkgs.writeShellScript "battery-monitoring-check" ''
    exec ${pkgs.battery-monitoring}/bin/battery-monitoring check \
      --url http://127.0.0.1:8787/soc \
      --threshold 25 --debounce 1 --interval 30 \
      --shutdown --shutdown-cmd ${pkgs.turnoff}/bin/turnoff \
      --webhook-file ${config.sops.secrets.battery-monitoring-discord-webhook.path}
  '';
in
{
  sops.secrets.battery-monitoring-email = {
    key = "anker/email";
  };
  sops.secrets.battery-monitoring-password = {
    key = "anker/password";
  };
  sops.secrets.battery-monitoring-country = {
    key = "anker/country";
  };

  # One combined secrets file for battery-monitoring --secrets-file.
  sops.templates."battery-monitoring-secrets".content = ''
    email: ${config.sops.placeholder.battery-monitoring-email}
    password: ${config.sops.placeholder.battery-monitoring-password}
    country: ${config.sops.placeholder.battery-monitoring-country}
  '';

  # Reuse the shared notifications Discord channel for critical alerts.
  sops.secrets.battery-monitoring-discord-webhook = {
    key = "discord/webhooks/notifications";
  };

  # Reporter: reads SOC of every Anker device on the account over cloud MQTT and
  # exposes GET /soc on the LAN (0.0.0.0 so Gatus can poll it). The --pn
  # default (C1000 Gen 2) is the primary the check shuts down on.
  local.launchd.services.battery-monitoring-serve = {
    enable = true;
    runAtLoad = true;
    keepAlive = true;
    waitForSecrets = true;
    command = ''
      ${pkgs.battery-monitoring}/bin/battery-monitoring serve \
        --host 0.0.0.0 --port 8787 --max-age 300 \
        --notify-step 10 --notify-on discharge \
        --webhook-file ${config.sops.secrets.battery-monitoring-discord-webhook.path} \
        --secrets-file ${config.sops.templates."battery-monitoring-secrets".path}
    '';
  };

  local.launchd.services.battery-monitoring-check = {
    enable = true;
    runAtLoad = true;
    keepAlive = true;
    waitForSecrets = true;
    command = "${checkCmd}";
  };
}
