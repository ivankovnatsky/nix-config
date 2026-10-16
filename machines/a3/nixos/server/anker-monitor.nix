{ config, pkgs, ... }:

let
  # ARMED: threshold 30, debounce 1, every 15m. 5% above mini's 25 so a3 (the
  # big draw) gets at least one poll in the window before mini shuts serve down
  # (a 2% gap could be skipped between two 15m polls). Runs as root so
  # `systemctl poweroff` needs no polkit/sudo grant (a user service is denied --
  # polkit requires an active seat session, which a lingering user manager lacks).
  checkCmd = pkgs.writeShellScript "anker-monitor-check-a3" ''
    exec ${pkgs.anker-monitor}/bin/anker-monitor check \
      --url http://${config.inventory.miniIp}:8787/soc \
      --threshold 30 --debounce 1 --interval 900 \
      --shutdown --shutdown-cmd '${config.systemd.package}/bin/systemctl poweroff' \
      --webhook-file ${config.sops.secrets.anker-discord-webhook.path}
  '';
in
{
  # Root-owned so the root check service can read it (default 0400 root:root).
  sops.secrets.anker-discord-webhook = {
    key = "discord/webhooks/notifications";
  };

  # Actor: poll mini's serve endpoint over the LAN and power a3 off on sustained
  # low SOC. Root system service (not a user service) so poweroff needs no auth.
  # No Anker creds here -- serve lives on mini (machines/Ivans-Mac-mini/home/server).
  systemd.services.anker-monitor-check = {
    description = "Anker C1000 low-battery shutdown check (a3)";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "exec";
      ExecStart = "${checkCmd}";
      Restart = "always";
      RestartSec = 30;
    };
  };
}
