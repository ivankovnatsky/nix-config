{ config, ... }:

let
  homePath = config.home.homeDirectory;
  pulumiSkills = "https://github.com/pulumi/agent-skills";
  gcxSkills = "https://github.com/grafana/gcx";
  peekabooSkills = "https://github.com/openclaw/Peekaboo";
in
{
  # Agent Skills, copied by tools into the shared ~/.agents/skills
  # (Codex, pi) and linked one by one into ~/.claude/skills (Claude Code
  # doesn't read ~/.agents/skills).
  # https://github.com/pulumi/agent-skills, https://github.com/grafana/gcx,
  # https://github.com/openclaw/Peekaboo
  local.tools.settings.skills = {
    sources = {
      pulumi = {
        url = pulumiSkills;
        subdir = "pulumi/skills";
      };
      pulumi-maintenance = {
        url = pulumiSkills;
        subdir = "package-maintenance/skills";
      };
      gcx = {
        url = gcxSkills;
        subdir = "claude-plugin/skills";
      };
      peekaboo = {
        url = peekabooSkills;
        subdir = "skills";
      };
    };
    targets = [ "${homePath}/.agents/skills" ];
    linkTargets = [ "${homePath}/.claude/skills" ];
    enable = [
      "pulumi/*"
      "pulumi-maintenance/pulumi-upgrade-provider"
      "gcx/gcx"
      "peekaboo/peekaboo"
    ];
  };
}
