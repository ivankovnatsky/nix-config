{ ... }:
{
  local.tools = {
    enable = true;

    settings = {
      npm.packages = {
        "@earendil-works/pi-coding-agent" = { };
        "@openai/codex" = { };
        "@steipete/summarize" = { };
      };

      # Python packages via uv tool install
      uv.packages = {
        "osxphotos" = { };
        "yt-dlp" = { };
        "gallery-dl" = { };
      };

      # .npmrc is already provided via `home/npm.nix` for this machine
      # npm.configFile = "";

      curlShell = {
        "https://claude.ai/install.sh" = "bash";
      };

      # Authenticate with /mcp in a Claude Code session after install.
      mcp.servers = {
        atlassian = {
          scope = "user";
          transport = "http";
          url = "https://mcp.atlassian.com/v2/mcp";
        };
      };
    };
  };
}
