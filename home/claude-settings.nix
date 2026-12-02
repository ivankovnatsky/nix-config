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
in
{
  # Same section and name as tools-config's templates.claude-settings: both share one state file.
  local.tools.settings.templates.claude-settings = {
    path = "${homePath}/.claude/settings.json";
    format = "json";
    content = claudeSettings;
    mode = "0644";
    backup = false;
    # Disabled: Claude writes sensitive data here (e.g. autoMode), so the live file is edited locally.
    skip = true;
  };

  local.tools.settings.files = [
    {
      source = "${pkgs.claude-statusline}/bin/claude-statusline";
      target = "${homePath}/.local/bin/claude-statusline";
      mode = "0755";
    }
  ];
}
