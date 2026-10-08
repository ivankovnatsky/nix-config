{ config, ... }:
{
  # Default git identity for this machine; kept in sops
  # (keys: git.{name,email}). Included by home/git.nix.
  sops.secrets."git/name" = { };
  sops.secrets."git/email" = { };

  sops.templates."git-identity" = {
    owner = config.system.primaryUser;
    content = ''
      [user]
        name = ${config.sops.placeholder."git/name"}
        email = ${config.sops.placeholder."git/email"}
        signingKey = ${config.sops.placeholder."git/email"}
    '';
  };
}
