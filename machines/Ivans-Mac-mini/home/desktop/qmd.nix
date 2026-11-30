{ config, ... }:
let
  storage = config.flags.externalStoragePath;
in
{
  local.agentSessions = {
    enable = true;
    dir = "${storage}/.local/share/agent-sessions";
  };

  local.qmd = {
    enable = true;
    cacheDir = "${storage}/.cache/qmd";
    waitForPath = storage;
    # qmd's default generate model is a Qwen3 fine-tune; gemma-3 is Google.
    # Rerank stays default: the BERT rerankers tested score flat in qmd 2.8.3.
    models.generate = "hf:ggml-org/gemma-3-1b-it-GGUF/gemma-3-1b-it-Q4_K_M.gguf";
    collections.notes = {
      path = "${config.home.homeDirectory}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes";
    };
  };

  # https://github.com/tobi/qmd
  local.tools.settings.skills = {
    sources.qmd = {
      url = "https://github.com/tobi/qmd";
      subdir = "skills";
    };
    targets = [ "${config.home.homeDirectory}/.agents/skills" ];
    enable = [ "qmd/qmd" ];
  };
}
