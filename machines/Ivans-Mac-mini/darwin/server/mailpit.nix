{
  config,
  pkgs,
  ...
}:

let
  certDir = "/var/lib/caddy/certificates/acme-v02.api.letsencrypt.org-directory";
  stateDir = "/var/lib/mailpit";
  inherit (config.local.launchd.services.mailpit) label;
in
{
  sops.secrets.mailpit-ui-username.key = "miniserve/mini/username";
  sops.secrets.mailpit-ui-password.key = "miniserve/mini/password";

  sops.templates."mailpit-ui-auth".content = ''
    ${config.sops.placeholder.mailpit-ui-username}:${config.sops.placeholder.mailpit-ui-password}
  '';

  local.launchd.services.mailpit = {
    enable = true;
    waitForSecrets = true;
    extraDirs = [ "${stateDir}/certs" ];
    preStart = ''
      /bin/chmod 700 ${stateDir}

      DOMAIN=$(cat ${config.sops.secrets.external-domain.path})
      WILDCARD_DIR="${certDir}/wildcard_.$DOMAIN"

      # Stable names for mailpit; Caddy's cert path embeds the domain
      /bin/ln -sf "$WILDCARD_DIR/wildcard_.$DOMAIN.crt" ${stateDir}/certs/cert.crt
      /bin/ln -sf "$WILDCARD_DIR/wildcard_.$DOMAIN.key" ${stateDir}/certs/cert.key
    '';
    command = ''
      ${pkgs.mailpit}/bin/mailpit \
        --database ${stateDir}/mailpit.db \
        --listen ${config.inventory.machineBindAddress}:8025 \
        --ui-auth-file ${config.sops.templates."mailpit-ui-auth".path} \
        --smtp ${config.inventory.machineBindAddress}:25 \
        --smtp-tls-cert ${stateDir}/certs/cert.crt \
        --smtp-tls-key ${stateDir}/certs/cert.key
    '';
  };

  # mailpit loads the TLS cert only at startup; restart weekly to pick up
  # Caddy's renewals (issued ~30 days before expiry).
  local.launchd.services.mailpit-restart = {
    enable = true;
    runAtLoad = false;
    keepAlive = false;
    command = "/bin/launchctl kickstart -k system/${label}";
    extraServiceConfig.StartCalendarInterval = {
      Weekday = 0;
      Hour = 4;
      Minute = 0;
    };
  };
}
