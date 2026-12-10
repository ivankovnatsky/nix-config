{
  config,
  lib,
  ...
}:
let
  # supertonic is installed via uv in home/tools.nix. The package pins the
  # Hugging Face revision it downloads; upstream is archived, no more fixes.
  # `tts` (tools repo) runs it; the model is fetched here at rebuild.
  supertonic = "${config.home.homeDirectory}/.local/bin/supertonic";
  modelDir = "${config.home.homeDirectory}/.cache/supertonic3";
in
{
  home.activation.supertonicModel = lib.hm.dag.entryAfter [ "manageTools" ] ''
    if [ -x "${supertonic}" ] && [ ! -f "${modelDir}/onnx/tts.json" ]; then
      $DRY_RUN_CMD "${supertonic}" download
    fi
  '';
}
