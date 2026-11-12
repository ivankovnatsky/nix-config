{
  config,
  pkgs,
  ...
}:

let
  homePath = config.home.homeDirectory;

  # pi-coding-agent settings. pi writes `lastChangelogVersion` itself on
  # upgrades; tools overwrites the file when it differs (backup = false), so
  # bump it here to keep the changelog from reappearing after each rebuild.
  piSettings = {
    lastChangelogVersion = "1.5.2";
    defaultProvider = "anthropic";
    defaultModel = "claude-opus-5-5";
    # Leave scrollback and mouse to the terminal instead of fullscreen.
    tuiMode = "regular";
  };

  piSettingsJson = (pkgs.formats.json { }).generate "pi-settings.json" piSettings;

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
  sops.secrets.anthropic-api-key = {
    key = "anthropicApiKey";
  };

  local.tools.settings.files = [
    {
      source = "${piSettingsJson}";
      target = "${homePath}/.pi/agent/settings.json";
      mode = "0644";
      backup = false;
    }
    {
      source = "${piAuthJson}";
      target = "${homePath}/.pi/agent/auth.json";
      mode = "0600";
    }
  ];

  # Shared global agent instructions, edited in place in ~/.codex.
  local.tools.settings.links = [
    {
      source = "${homePath}/.codex/AGENTS.md";
      target = "${homePath}/.pi/agent/AGENTS.md";
    }
  ];
}
