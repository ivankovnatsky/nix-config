{
  config,
  pkgs,
  ...
}:

let
  homePath = config.home.homeDirectory;

  # pi-coding-agent settings. pi writes `lastChangelogVersion` itself on
  # upgrades; tools redeploys the whole file when it differs, so bump it here
  # to avoid the changelog reappearing after each rebuild.
  piSettings = {
    lastChangelogVersion = "1.1.0";
    defaultProvider = "anthropic";
    defaultModel = "claude-opus-5-5";
  };

  piSettingsJson = (pkgs.formats.json { }).generate "pi-settings.json" piSettings;
in
{
  local.tools.settings.files = [
    {
      source = "${piSettingsJson}";
      target = "${homePath}/.pi/agent/settings.json";
      mode = "0644";
    }
  ];
}
