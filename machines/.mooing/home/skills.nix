{ config, ... }:

let
  homePath = config.home.homeDirectory;
  pulumiSkills = "https://github.com/pulumi/agent-skills";
in
{
  # Agent Skills, copied by tools into the shared ~/.agents/skills
  # (Codex, Gemini CLI). https://github.com/pulumi/agent-skills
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
    };
    targets = [ "${homePath}/.agents/skills" ];
    enable = [
      "pulumi/*"
      "pulumi-maintenance/pulumi-upgrade-provider"
    ];
  };
}
