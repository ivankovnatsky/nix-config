{ config, username, ... }:
{
  services.openssh.enable = true;

  users.users.${username}.openssh.authorizedKeys.keys = [
    config.inventory.sshKeys.a3
  ];
}
