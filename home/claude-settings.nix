{
  config,
  pkgs,
  ...
}:

let
  homePath = config.home.homeDirectory;
  # Static Claude Code settings live in ./claude-settings.json so they can
  # be diffed directly against the deployed ~/.claude/settings.json. The
  # `@HOME@` / `@HOME_WORK_PATH@` placeholders are the only machine-specific
  # bits.
  #
  # Diff source against the live file:
  #   diff ~/.claude/settings.json home/claude-settings.json
  # (path lines differ by placeholder)
  #
  # See: https://docs.anthropic.com/en/docs/claude-code/settings
  baseSettings = builtins.fromJSON (
    builtins.replaceStrings [ "@HOME@" "@HOME_WORK_PATH@" ] [ homePath config.flags.homeWorkPath ] (
      builtins.readFile ./claude-settings.json
    )
  );

  claudeSettings = baseSettings;

  # `pkgs.formats.json` pretty-prints via `jq`, so the deployed file
  # stays human-readable and the tools activation diff shows real
  # line-level changes instead of one squashed line.
  claudeSettingsJson = (pkgs.formats.json { }).generate "claude-settings.json" claudeSettings;
in
{
  local.tools.settings.files = [
    {
      source = "${claudeSettingsJson}";
      target = "${homePath}/.claude/settings.json";
      mode = "0644";
    }
    {
      source = "${pkgs.claude-statusline}/bin/claude-statusline";
      target = "${homePath}/.local/bin/claude-statusline";
      mode = "0755";
    }
  ];
}
