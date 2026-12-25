{ config, lib, ... }:

{
  # Null so that /etc/localtime is not managed by environment.etc.
  time.timeZone = null;

  sops.secrets.time-zone.key = "timeZone";

  system.activationScripts.localtime = lib.stringAfter [ "etc" "setupSecrets" ] ''
    zone=$(cat ${config.sops.secrets.time-zone.path}) || zone=
    if [ -n "$zone" ] && [ -f "/etc/zoneinfo/$zone" ]; then
      ln -sfn "/etc/zoneinfo/$zone" /etc/localtime
    else
      echo "time-zone secret is missing or not a known zone; not setting /etc/localtime (UTC if absent)" >&2
    fi
  '';
}
