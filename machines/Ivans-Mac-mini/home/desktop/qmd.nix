{ config, ... }:
let
  storage = config.flags.externalStoragePath;
in
{
  local.agentSessions = {
    enable = true;
    dir = "${storage}/.local/share/agent-sessions";
  };

  local.qmd = {
    enable = true;
    cacheDir = "${storage}/.cache/qmd";
    waitForPath = storage;
    collections.notes = {
      path = "${config.home.homeDirectory}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes";
    };
  };

  # https://github.com/tobi/qmd
  local.tools.settings.skills = {
    sources.qmd = {
      url = "https://github.com/tobi/qmd";
      subdir = "skills";
    };
    targets = [ "${config.home.homeDirectory}/.agents/skills" ];
    enable = [ "qmd/qmd" ];
  };
}
