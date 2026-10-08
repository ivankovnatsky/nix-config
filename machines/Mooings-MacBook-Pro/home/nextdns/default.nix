{
  # Secrets (API key, profile id) come from darwin/nextdns.
  local.services.nextdns-mgmt.mooing = {
    enable = true;
    profileFile = ./profile.json;
  };
}
