{
  config,
  pkgs,
  lib,
}:

# Shared launchd agent for the *arr services. config.xml is rewritten at start:
# BindAddress "*" so a missing interface can't stop the service, and ApiKey
# from sops so arr-mgmt and Prowlarr's app sync use the same key.
{
  name,
  package,
  binary,
  apiKeySecret,
  extraDirs ? [ ],
  environment ? { },
}:
let
  dataDir = "${config.flags.externalStoragePath}/.${name}";
  sed = "${pkgs.gnused}/bin/sed";
in
{
  enable = true;
  waitForPath = config.flags.externalStoragePath;
  waitForSecrets = true;
  inherit dataDir extraDirs;
  preStart = ''
    if [ -f "${dataDir}/config.xml" ]; then
      API_KEY=$(cat ${config.sops.secrets.${apiKeySecret}.path})
      ${sed} -i \
        -e 's|<BindAddress>[^<]*</BindAddress>|<BindAddress>*</BindAddress>|' \
        -e "s|<ApiKey>[^<]*</ApiKey>|<ApiKey>$API_KEY</ApiKey>|" \
        "${dataDir}/config.xml"
    fi
  '';
  environment = {
    DOTNET_SYSTEM_GLOBALIZATION_INVARIANT = "1";
    # The app lives in the read-only store; its own updater must not run.
    "${lib.toUpper name}__UPDATE__MECHANISM" = "External";
  }
  // environment;
  command = "${lib.getExe' package binary} -nobrowser -data=${dataDir}";
}
