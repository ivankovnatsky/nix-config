{ config, ... }:
let
  storage = config.flags.externalStoragePath;
in
{
  flags.toolsPrefix = storage;

  home.sessionVariables.HF_HOME = "${storage}/.cache/huggingface";

  programs.go.env.GOCACHE = "${storage}/.cache/go-build";

  # uv.toml has no setting for this; the env var is the only knob.
  home.sessionVariables.UV_PYTHON_INSTALL_DIR = "${storage}/.local/share/uv/python";
  # uv skips uv.toml under a temp HOME or --no-config; the env var still applies.
  home.sessionVariables.UV_CACHE_DIR = "${storage}/.cache/uv";
}
