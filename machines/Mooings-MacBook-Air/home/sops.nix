{ config, ... }:
{
  # Home-manager sops for the Mooing secrets file; decrypts with the user SSH
  # key (&mooings-macbook-air-user in .sops.yaml).
  imports = [ ../secrets/sops-nix.nix ];

  sops.age.sshKeyPaths = [ "${config.home.homeDirectory}/.ssh/id_ed25519" ];
}
