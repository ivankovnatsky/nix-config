{ config, lib, ... }:

let
  homePath = config.home.homeDirectory;
  pulumiSkills = "https://github.com/pulumi/agent-skills";
  gcxSkills = "https://github.com/grafana/gcx";
  peekabooSkills = "https://github.com/openclaw/Peekaboo";
  qmdSkills = "https://github.com/tobi/qmd";
  obsidianSkills = "https://github.com/kepano/obsidian-skills";
  awsSkills = "https://github.com/aws/agent-toolkit-for-aws";
  # Source name -> dir under skills/specialized-skills; every skill in each
  awsSpecialized = {
    aws-analytics = "analytics-skills";
    aws-billing = "aws-billing-and-cost-management-skills";
    aws-database = "database-skills";
    aws-ec2 = "ec2-skills";
    aws-end-user-computing = "end-user-computing-skills";
    aws-networking = "networking-and-content-delivery-skills";
    aws-operations = "operations-skills";
    aws-security-identity = "security-and-identity-skills";
    aws-serverless = "serverless-skills";
    aws-storage = "storage-skills";
  };
in
{
  # Agent Skills, copied by tools into the shared ~/.agents/skills
  # (Codex, pi). Claude Code doesn't read it, so ~/.claude/skills links to
  # the whole dir; claude.ai synced skills land there as synced/.
  # https://github.com/pulumi/agent-skills, https://github.com/grafana/gcx,
  # https://github.com/openclaw/Peekaboo, https://github.com/tobi/qmd,
  # https://github.com/kepano/obsidian-skills (defuddle CLI via home/tools.nix),
  # https://github.com/aws/agent-toolkit-for-aws (skills only, no MCP or rules)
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
      obsidian = {
        url = obsidianSkills;
        subdir = "skills";
      };
      aws-core = {
        url = awsSkills;
        subdir = "plugins/aws-core/skills";
      };
    }
    // lib.mapAttrs (_: dir: {
      url = awsSkills;
      subdir = "skills/specialized-skills/${dir}";
    }) awsSpecialized;
    targets = [ "${homePath}/.agents/skills" ];
    enable = [
      "pulumi/*"
      "pulumi-maintenance/pulumi-upgrade-provider"
      "gcx/gcx"
      "peekaboo/peekaboo"
      "qmd/qmd"
      "obsidian/obsidian-markdown"
      "obsidian/obsidian-bases"
      "obsidian/json-canvas"
      "obsidian/obsidian-cli"
      "obsidian/defuddle"
      "aws-core/aws-compute"
      "aws-core/aws-containers"
      "aws-core/aws-database"
      "aws-core/aws-iam"
      "aws-core/aws-investigation"
      "aws-core/aws-security"
      "aws-core/aws-serverless"
      "aws-core/aws-storage"
      "aws-core/aws-well-architected-review"
      "aws-core/launch-with-aws"
      "aws-core/signing-in-to-aws"
    ]
    ++ map (name: "${name}/*") (lib.attrNames awsSpecialized);
  };

  local.tools.settings.links = [
    {
      source = "${homePath}/.agents/skills";
      target = "${homePath}/.claude/skills";
    }
  ];
}
