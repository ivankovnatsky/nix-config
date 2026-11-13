{ ... }:
{
  local.tools = {
    enable = true;

    settings = {
      npm.packages = {
        "@earendil-works/pi-coding-agent" = { };
        "@openai/codex" = { };
        "@steipete/summarize" = { };
        "@tobilu/qmd" = { };
        "@xai-official/grok" = { };
        "defuddle" = { };
      };

      # Python packages via uv tool install
      uv.packages = {
        "osxphotos" = { };
        "yt-dlp" = { };
        "gallery-dl" = { };
        "awscurl" = { };
        "piper-tts" = { };
        "supertonic" = { };
      };

      # .npmrc is already provided via `home/npm.nix` for this machine
      # npm.configFile = "";

      curlShell = {
        "https://claude.ai/install.sh" = "bash";
      };
    };
  };
}
