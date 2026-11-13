{
  config,
  lib,
  pkgs,
  ...
}:
let
  # piper-tts is installed via uv in home/tools.nix
  python = "${config.home.homeDirectory}/.local/share/uv/tools/piper-tts/bin/python";
  piper = "${config.home.homeDirectory}/.local/bin/piper";
  voicesDir = "${config.xdg.dataHome}/piper/voices";
  voices = [ "uk_UA-tetiana-high" ];
  defaultVoice = "uk_UA-tetiana-high";

  # piper-uk IN.txt OUT.mp3 [VOICE]: text file to MP3. eSpeak reads some
  # symbols aloud (quotes as "лапки", "…" as "три крапки"), so strip or
  # replace them first.
  piperUk = pkgs.writeShellScriptBin "piper-uk" ''
    set -euo pipefail
    if [ $# -lt 2 ]; then
      echo "usage: piper-uk IN.txt OUT.mp3 [VOICE]" >&2
      exit 1
    fi
    voice="''${3:-${defaultVoice}}"
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    perl -CSD -Mutf8 -pe 's/[«»"„“”]//g; s/…/./g; s/\s*&\s*/ і /g; s/\// /g' "$1" > "$tmp/clean.txt"
    "${piper}" -m "${voicesDir}/$voice.onnx" -i "$tmp/clean.txt" -f "$tmp/out.wav" --sentence-silence 0.4
    ffmpeg -loglevel error -n -i "$tmp/out.wav" -ac 1 -b:a 64k "$2"
  '';
in
{
  home.packages = [ piperUk ];

  home.activation.piperVoices = lib.hm.dag.entryAfter [ "manageTools" ] ''
    for voice in ${lib.concatStringsSep " " voices}; do
      if [ -x "${python}" ] && [ ! -f "${voicesDir}/$voice.onnx" ]; then
        $DRY_RUN_CMD "${python}" -m piper.download_voices --data-dir "${voicesDir}" "$voice"
      fi
    done
  '';
}
