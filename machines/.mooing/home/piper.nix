{
  config,
  lib,
  ...
}:
let
  # piper-tts is installed via uv in home/tools.nix; `tts` (tools repo) runs it
  python = "${config.home.homeDirectory}/.local/share/uv/tools/piper-tts/bin/python";
  voicesDir = "${config.xdg.dataHome}/piper/voices";
  # Voices `tts -e piper` picks per language
  voices = [
    "uk_UA-tetiana-high"
    "en_US-lessac-high"
  ];
in
{
  home.activation.piperVoices = lib.hm.dag.entryAfter [ "manageTools" ] ''
    for voice in ${lib.concatStringsSep " " voices}; do
      if [ -x "${python}" ] && [ ! -f "${voicesDir}/$voice.onnx" ]; then
        $DRY_RUN_CMD "${python}" -m piper.download_voices --data-dir "${voicesDir}" "$voice"
      fi
    done
  '';
}
