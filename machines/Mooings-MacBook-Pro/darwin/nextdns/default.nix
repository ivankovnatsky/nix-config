{ config, ... }:
let
  user = config.system.primaryUser;
in
{
  # Read by home/nextdns via nextdns-mgmt's --api-key-file/--profile-id-file.
  sops.secrets = {
    nextdns-api-key = {
      key = "nextDNS/apiKey";
      owner = user;
    };
    nextdns-profile-mooing = {
      key = "nextDNS/profileId";
      owner = user;
    };
  };
}
