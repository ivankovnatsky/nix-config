{ osConfig, ... }:
{
  # Secrets (API key, profile id) come from darwin/nextdns.
  local.services.nextdns-mgmt.mooing = {
    enable = true;
    profileFile = ./profile.json;
    apiKeyFile = osConfig.sops.secrets.nextdns-api-key.path;
    profileIdFile = osConfig.sops.secrets.nextdns-profile-mooing.path;
  };
}
