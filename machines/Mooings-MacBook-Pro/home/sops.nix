{ config, ... }:
{
  # Home-manager sops for this machine's own secrets file; decrypts with the
  # user SSH key (&mooings-macbook-pro-user in .sops.yaml).
  imports = [ ../secrets/sops-nix.nix ];

  sops.age.sshKeyPaths = [ "${config.home.homeDirectory}/.ssh/id_ed25519" ];
}
