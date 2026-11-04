{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.local.agentSessions;
  home = config.home.homeDirectory;
  configFile = (pkgs.formats.json { }).generate "agent-sessions.json" {
    inherit (cfg) dir sources;
  };
in
{
  options.local.agentSessions = {
    enable = mkEnableOption "archive agent transcripts and index them in qmd as `sessions`";

    dir = mkOption {
      type = types.str;
      default = "${home}/.local/share/agent-sessions";
      description = "Holds raw/ (transcript copies) and md/ (qmd input). Keep it out of synced dirs: transcripts can hold secrets.";
    };

    sources = mkOption {
      type = types.attrsOf types.str;
      default = {
        claude = "${home}/.claude/projects";
        codex = "${home}/.codex/sessions";
        pi = "${home}/.pi/agent/sessions";
        grok = "${home}/.grok/sessions";
      };
      description = "Transcript dir per agent (claude, codex, pi, grok); missing dirs are skipped.";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        # The job's mkdir and qmd collection add don't expand ~.
        assertion = hasPrefix "/" cfg.dir;
        message = "local.agentSessions.dir must be an absolute path";
      }
    ];

    local.qmd.collections.sessions = {
      path = "${cfg.dir}/md";
      context = "Past agent sessions (Claude Code, Codex, Grok, pi): user and assistant text only";
    };

    # Runs in the hourly qmd-update job, before qmd adds collections and
    # updates. A failed export must not block the notes index; qmd
    # collection add exits non-zero (set -e) if md/ is missing.
    local.launchd.services.qmd-update.preStart = mkBefore ''
      /bin/mkdir -p ${escapeShellArg "${cfg.dir}/md"}
      ${pkgs.agent-sessions}/bin/agent-sessions ${configFile} || echo "agent-sessions failed"
    '';
  };
}
