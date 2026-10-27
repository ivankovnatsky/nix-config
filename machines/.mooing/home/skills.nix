{ config, ... }:

let
  homePath = config.home.homeDirectory;
  pulumiSkills = "https://github.com/pulumi/agent-skills";
  gcxSkills = "https://github.com/grafana/gcx";
  peekabooSkills = "https://github.com/openclaw/Peekaboo";
  qmdSkills = "https://github.com/tobi/qmd";
in
{
  # Agent Skills, copied by tools into the shared ~/.agents/skills
  # (Codex, pi). Claude Code doesn't read it, so ~/.claude/skills links to
  # the whole dir; claude.ai synced skills land there as synced/.
  # https://github.com/pulumi/agent-skills, https://github.com/grafana/gcx,
  # https://github.com/openclaw/Peekaboo, https://github.com/tobi/qmd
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
      qmd = {
        url = qmdSkills;
        subdir = "skills";
      };
    };
    targets = [ "${homePath}/.agents/skills" ];
    enable = [
      "pulumi/*"
      "pulumi-maintenance/pulumi-upgrade-provider"
      "gcx/gcx"
      "peekaboo/peekaboo"
      "qmd/qmd"
    ];
  };

  local.tools.settings.links = [
    {
      source = "${homePath}/.agents/skills";
      target = "${homePath}/.claude/skills";
    }
  ];
}
