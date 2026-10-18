{ config, pkgs, ... }:

# mini is the always-on host, so it runs both the serve reporter (the only
# process holding Anker cloud creds) and its own check against localhost.
# a3 runs a check against mini over the LAN (machines/a3/nixos/server/anker-monitor.nix).
# ARMED: mini threshold 25 is below a3's 27 so a3 (the big draw) sheds first
# while mini's serve is still up; mini is the last to go.
# Shutdown uses turnoff (osascript System Events) -- no sudo/root, works for the
# logged-in GUI user. NOTE: the launchd agent needs Automation (TCC) permission
# to control System Events; the first real shutdown may prompt/deny until granted.

let
  checkCmd = pkgs.writeShellScript "anker-monitor-check" ''
    exec ${pkgs.anker-monitor}/bin/anker-monitor check \
      --url http://127.0.0.1:8787/soc \
      --threshold 25 --debounce 1 --interval 30 \
      --shutdown --shutdown-cmd ${pkgs.turnoff}/bin/turnoff \
      --webhook-file ${config.sops.secrets.anker-discord-webhook.path}
  '';
in
{
  sops.secrets.anker-email = {
    key = "anker/email";
  };
  sops.secrets.anker-password = {
    key = "anker/password";
  };
  sops.secrets.anker-country = {
    key = "anker/country";
  };

  # One combined secrets file for anker-monitor --secrets-file.
  sops.templates."anker-secrets".content = ''
    email: ${config.sops.placeholder.anker-email}
    password: ${config.sops.placeholder.anker-password}
    country: ${config.sops.placeholder.anker-country}
  '';

  # Reuse the shared notifications Discord channel for critical alerts.
  sops.secrets.anker-discord-webhook = {
    key = "discord/webhooks/notifications";
  };

  # Reporter: reads SOC of every Anker device on the account over cloud MQTT and
  # exposes GET /soc on the LAN (0.0.0.0 so a3's check can poll it). The --pn
  # default (C1000 Gen 2) is the primary the checks shut down on.
  local.launchd.services.anker-monitor-serve = {
    enable = true;
    runAtLoad = true;
    keepAlive = true;
    waitForSecrets = true;
    command = ''
      ${pkgs.anker-monitor}/bin/anker-monitor serve \
        --host 0.0.0.0 --port 8787 --max-age 300 \
        --notify-step 10 --notify-on discharge \
        --webhook-file ${config.sops.secrets.anker-discord-webhook.path} \
        --secrets-file ${config.sops.templates."anker-secrets".path}
    '';
  };

  local.launchd.services.anker-monitor-check = {
    enable = true;
    runAtLoad = true;
    keepAlive = true;
    waitForSecrets = true;
    command = "${checkCmd}";
  };
}
