{
  config,
  lib,
  pkgs,
  ...
}:
let
  homePath = config.home.homeDirectory;
  storage = config.flags.externalStoragePath;
  uvPythonDir = "${storage}/.local/share/uv/python";
  uvCacheDir = "${storage}/.cache/uv";

  # Config files rather than env vars so `tools deploy` during activation
  # (no shell rc) uses the same locations.
  uvToml = pkgs.writeText "uv.toml" ''
    link-mode = "copy"
    cache-dir = "${uvCacheDir}"
    python-preference = "only-managed"
  '';

  bunfigToml = pkgs.writeText "bunfig.toml" ''
    [install]
    globalDir = "${storage}/.bun/install/global"
    globalBinDir = "${storage}/.bun/bin"

    [install.cache]
    dir = "${storage}/.bun/install/cache"
  '';
in
{
  home.sessionVariables.HF_HOME = "${storage}/.cache/huggingface";

  programs.go.env.GOCACHE = "${storage}/.cache/go-build";

  # uv.toml has no setting for this; the env var is the only knob.
  home.sessionVariables.UV_PYTHON_INSTALL_DIR = uvPythonDir;
  # uv skips uv.toml under a temp HOME or --no-config; the env var still applies.
  home.sessionVariables.UV_CACHE_DIR = uvCacheDir;
  home.activation.uvPythonInstallDir =
    lib.hm.dag.entryBetween [ "manageTools" ] [ "writeBoundary" ]
      ''
        export UV_PYTHON_INSTALL_DIR=${uvPythonDir}
      '';

  local.tools = {
    enable = true;
    toolsPrefix = storage;

    settings = {
      settingsctl = {
        path = "${pkgs.settingsctl}/bin/settings";
        fullDiskAccess = [
          "bash"
          "determinate-nixd"
          "kitty"
          "smbd"
          "sops-install-secrets"
          "Terminal"
        ];
        accessibility = [
          "Amethyst"
          "Hammerspoon"
          "Mac Mouse Fix Helper"
          "Terminal"
          "kitty"
        ];
        loginItems = [
          "Hammerspoon"
          "Mac Mouse Fix"
        ];
      };

      npm.packages = {
        "@earendil-works/pi-coding-agent" = { };
        "@openai/codex" = { };
        "@bitwarden/cli" = { };
        "@steipete/summarize" = { };
        "@xai-official/grok" = { };
        hunkdiff.binary = "hunk";
      };

      # Python packages via uv tool install
      uv.packages = {
        "osxphotos" = { };
        "yt-dlp" = {
          source = "yt-dlp[default,curl-cffi]";
        };
        "mlx-whisper" = { };
        "gallery-dl" = { };
      };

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

      # tools, not home.file: tools-config shares the state file and adopts
      # these same targets.
      files = [
        {
          source = "${uvToml}";
          target = "${homePath}/.config/uv/uv.toml";
          mode = "0644";
        }
        {
          source = "${bunfigToml}";
          target = "${homePath}/.bunfig.toml";
          mode = "0644";
        }
      ];
    };
  };
}
