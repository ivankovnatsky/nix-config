{ pkgs, ... }:

let
  # tools-config runs the AUR postgresql16 on this same data dir under Arch;
  # keep the major version and extensions in step.
  pgDataDir = "/storage/data/system/var/lib/postgresql/16";
in
{
  systemd.tmpfiles.rules = [
    "d /storage/data/photos 0700 immich immich -"
    "d ${pgDataDir} 0700 postgres postgres -"
    "Z ${pgDataDir} - postgres postgres -"
  ];

  services.postgresql = {
    package = pkgs.postgresql_16;
    dataDir = pgDataDir;
  };

  # Save api key in sops secrets: API key from web UI → Account Settings → API
  # Keys.
  services.immich = {
    enable = true;
    host = "0.0.0.0";
    openFirewall = true;
    mediaLocation = "/storage/data/photos";
  };

  systemd.services.immich-server.unitConfig.RequiresMountsFor = [ "/storage" ];
}
