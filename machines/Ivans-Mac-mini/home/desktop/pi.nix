{
  config,
  pkgs,
  ...
}:

let
  homePath = config.home.homeDirectory;

  # pi runs a `!`-prefixed key as a command, so the key stays out of the store.
  piAuth = {
    anthropic = {
      type = "api_key";
      key = "!cat ${config.sops.secrets.anthropic-api-key.path}";
    };
  };

  piAuthJson = (pkgs.formats.json { }).generate "pi-auth.json" piAuth;
in
{
  local.tools.settings.files = [
    {
      source = "${piAuthJson}";
      target = "${homePath}/.pi/agent/auth.json";
      mode = "0600";
    }
  ];
}
