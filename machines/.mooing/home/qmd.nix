{
  config,
  lib,
  pkgs,
  ...
}:
let
  home = config.home.homeDirectory;
in
{
  local.agentSessions.enable = true;

  # Runs at :30, after brctl-download-notes (:00) pulls the vault down from iCloud.
  local.qmd = {
    enable = true;
    # qmd's default generate model is a Qwen3 fine-tune; gemma-3 is Google.
    # Rerank stays default: the BERT rerankers tested score flat in qmd 2.8.3.
    models.generate = "hf:ggml-org/gemma-3-1b-it-GGUF/gemma-3-1b-it-Q4_K_M.gguf";
    collections.notes = {
      path = "${home}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes";
    };
    # screenshot-ocr writes md here (creates the dir itself).
    collections.screenshots = {
      path = "${home}/.local/share/screenshots/md";
      context = "Screenshots: OCR text";
    };
  };

  # OCR new screenshots before qmd adds collections and updates.
  local.launchd.services.qmd-update.preStart = lib.mkBefore ''
    ${pkgs.screenshot-ocr}/bin/screenshot-ocr || echo "screenshot-ocr failed"
  '';
}
