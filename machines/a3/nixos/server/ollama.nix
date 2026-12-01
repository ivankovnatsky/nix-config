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

  # Same ids the DynamicUser had, so the copied files need no chown.
  users.users.ollama.uid = 61547;
  users.groups.ollama.gid = 61547;

  systemd.services.ollama.unitConfig.RequiresMountsFor = "/storage";

  # The service user must traverse every parent of its home.
  systemd.tmpfiles.rules = [
    "d /storage/data/system/var 0755 root root -"
    "d /storage/data/system/var/lib 0755 root root -"
    "d /storage/data/system/var/lib/private 0755 root root -"
    "d ${home} 0700 ollama ollama -"
  ];
}
