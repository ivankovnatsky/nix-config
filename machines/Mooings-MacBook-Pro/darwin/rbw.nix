{ config, pkgs, ... }:
let
  server = config.sops.placeholder."rbw/server";
in
{
  # rbw config, linked by home/rbw.nix.
  sops.secrets."rbw/email" = { };
  sops.secrets."rbw/server" = { };

  sops.templates."rbw-config.json" = {
    owner = config.system.primaryUser;
    content = builtins.toJSON {
      email = config.sops.placeholder."rbw/email";
      # rbw derives /api, /identity and /notifications from base_url.
      base_url = "https://vault.${server}";
      ui_url = "https://vault.${server}";
      lock_timeout = 2419200;
      # The rbw agent background-syncs on its own while running.
      sync_interval = 60 * 60; # 1 hour
      pinentry = "${pkgs.pinentry-tty}/bin/pinentry-tty";
    };
  };
}
