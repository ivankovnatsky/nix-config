{ pkgs, ... }:
let
  home = "/storage/data/system/var/lib/private/ollama";
in
{
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
    user = "ollama";
    inherit home;
    host = "0.0.0.0";
    openFirewall = true;
    environmentVariables = {
      OLLAMA_CONTEXT_LENGTH = "211920";
    };
    syncModels = true;
    loadModels = [
      "gemma4:26b"
    ];
  };

  systemd.services.ollama.unitConfig.RequiresMountsFor = "/storage";

  systemd.tmpfiles.rules = [
    "d ${home} 0700 ollama ollama -"
    "Z ${home} - ollama ollama -"
  ];
}
