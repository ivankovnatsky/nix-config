{ config, ... }:
let
  stateDir = "/storage/data/system/var/lib/private/open-webui";
in
{
  # WEBUI_URL needs the public domain so OAuth redirects and email/link
  # generation work correctly. external-domain is a sops secret, so render it
  # via a sops template and feed the result to the service via environmentFile.
  sops.templates."open-webui.env" = {
    content = ''
      WEBUI_URL=https://openwebui.${config.sops.placeholder.external-domain}
    '';
    restartUnits = [ "open-webui.service" ];
  };

  services.open-webui = {
    enable = true;
    inherit stateDir;
    host = "0.0.0.0";
    port = 8091;
    openFirewall = true;
    environmentFile = config.sops.templates."open-webui.env".path;
    environment = {
      OLLAMA_BASE_URLS = "http://127.0.0.1:${toString config.services.ollama.port}";

      ENABLE_WEB_SEARCH = "true";
      DEFAULT_MODELS = "gemma4:26b";

      SCARF_NO_ANALYTICS = "true";
      DO_NOT_TRACK = "true";
      ANONYMIZED_TELEMETRY = "false";
      ENABLE_VERSION_UPDATE_CHECK = "false";
    };
  };

  users.users.open-webui = {
    isSystemUser = true;
    group = "open-webui";
    home = stateDir;
  };
  users.groups.open-webui = { };

  systemd.services.open-webui = {
    unitConfig.RequiresMountsFor = "/storage";
    serviceConfig = {
      User = "open-webui";
      Group = "open-webui";
      ReadWritePaths = [ stateDir ];
    };
  };

  systemd.tmpfiles.rules = [
    "d ${stateDir} 0700 open-webui open-webui -"
    "Z ${stateDir} - open-webui open-webui -"
  ];
}
