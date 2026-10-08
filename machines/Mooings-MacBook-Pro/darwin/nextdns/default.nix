{ config, ... }:
let
  user = config.system.primaryUser;
  # nextdns-mgmt reads secrets from the home-manager sops-nix location.
  secretsDir = "${config.users.users.${user}.home}/.config/sops-nix/secrets";
in
{
  sops.secrets = {
    nextdns-api-key = {
      key = "nextDNS/apiKey";
      owner = user;
      path = "${secretsDir}/nextdns-api-key";
    };
    nextdns-profile-mooing = {
      key = "nextDNS/profileId";
      owner = user;
      path = "${secretsDir}/nextdns-profile-mooing";
    };
  };
}
