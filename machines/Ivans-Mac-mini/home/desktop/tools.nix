{ config, ... }:
{
  home.sessionVariables.HF_HOME = "${config.flags.externalStoragePath}/.cache/huggingface";

  local.tools = {
    enable = true;
    toolsPrefix = config.flags.homeWorkPath;
    goPath = "${config.flags.externalStoragePath}/.go";

    settings = {
      npm.packages = {
        "@earendil-works/pi-coding-agent" = { };
        "@openai/codex" = { };
        "@bitwarden/cli" = { };
        "@steipete/summarize" = { };
      };

      # Python packages via uv tool install
      uv.packages = {
        "osxphotos" = { };
        "yt-dlp" = {
          source = "yt-dlp[default,curl-cffi]";
        };
        "mlx-whisper" = { };
      };

      go.packages = { };

      pi.packages = {
        "npm:pi-antigravity" = { };
      };

      # .npmrc is already provided via `home/npm.nix` for this machine
      # npm.configFile = "";

      curlShell = {
        "https://claude.ai/install.sh" = "bash";
        "https://antigravity.google/cli/install.sh" = "bash";
      };

      # No MCP servers for this host currently; add here if needed later
      mcp.servers = { };
    };
  };
}
