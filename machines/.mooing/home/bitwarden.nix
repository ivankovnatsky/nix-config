{ ... }:
{
  # Installed via npm like on mini. One-time after first install:
  #   bw config server https://vault.bitwarden.eu
  #   bw login --sso
  local.tools.settings.npm.packages."@bitwarden/cli" = { };
}
