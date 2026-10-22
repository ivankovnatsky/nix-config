{ config, ... }:

let
  homePath = config.home.homeDirectory;
  pulumiSkills = "https://github.com/pulumi/agent-skills";
  gcxSkills = "https://github.com/grafana/gcx";
in
{
  # Agent Skills, copied by tools into the shared ~/.agents/skills
  # (Codex, Gemini CLI) and ~/.claude/skills (Claude Code).
  # https://github.com/pulumi/agent-skills, https://github.com/grafana/gcx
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
    };
    targets = [
      "${homePath}/.agents/skills"
      "${homePath}/.claude/skills"
    ];
    enable = [
      "pulumi/*"
      "pulumi-maintenance/pulumi-upgrade-provider"
      "gcx/gcx"
    ];
  };
}
