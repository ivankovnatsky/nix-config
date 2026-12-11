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
    inherit (cfg) dir sources full;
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

    full = mkOption {
      type = types.bool;
      default = false;
      description = "Write full transcripts to md/ (untruncated messages, thinking, tool calls and unredacted tool output, subagent files) instead of user and assistant text only. About 25x the size; switching rewrites every file once.";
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
      context =
        "Past agent sessions (Claude Code, Codex, Grok, pi): "
        + (
          if cfg.full then
            "full transcripts with thinking, tool calls and output, and subagents"
          else
            "user and assistant text only"
        );
    };

    # Runs in the hourly qmd-update job, before qmd adds collections and
    # updates. A failed export must not block the notes index; qmd
    # collection add exits non-zero (set -e) if md/ is missing.
    local.launchd.services.qmd-update.preStart = mkBefore ''
      /bin/mkdir -p ${escapeShellArg "${cfg.dir}/md"}
      PATH="${pkgs.rsync}/bin:$PATH" ${config.flags.toolsBin}/agent-sessions ${configFile} || echo "agent-sessions failed"
    '';
  };
}
