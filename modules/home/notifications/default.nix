{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.local.services.notifications;

  hhmmType = types.strMatching "([01]?[0-9]|2[0-3]):[0-5][0-9]";
in
{
  options.local.services.notifications = {
    discordWebhookFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = ''
        Path to a file containing a Discord webhook URL, shared by all
        notification features that target Discord.
      '';
    };

    digest = {
      enable = mkEnableOption "daily flush of the shared notification digest";

      at = mkOption {
        type = hhmmType;
        default = "21:00";
        example = "21:00";
        description = ''
          Local time (HH:MM) at which to post all pending digest
          notifications. Producers (reposync, rebuild) record failures into
          a shared state file instead of alerting immediately; this job posts
          whatever is still pending and clears it. Anything a producer cleared
          before this time (e.g. a repo that re-synced, or a rebuild that
          later succeeded) is dropped silently and never reaches Discord.
        '';
      };
    };
  };

  config = mkMerge [
    (mkIf (cfg.digest.enable && pkgs.stdenv.hostPlatform.isLinux) {
      systemd.user.services.notifications-digest = {
        Unit.Description = "Flush the shared notification digest to Discord";
        Service = {
          Type = "oneshot";
          ExecStart = "${config.flags.toolsBin}/notifications digest-flush";
        };
      };

      systemd.user.timers.notifications-digest = {
        Unit.Description = "Daily notification digest flush";
        Timer = {
          OnCalendar = "*-*-* ${cfg.digest.at}:00";
          Persistent = true;
          Unit = "notifications-digest.service";
        };
        Install.WantedBy = [ "timers.target" ];
      };
    })
  ];
}
