{
  config,
  pkgs,
  username,
  ...
}:

{
  users.users.${username} = {
    shell = pkgs.fish;
    linger = true;
    openssh.authorizedKeys.keys = [
      config.inventory.sshKeys.mini
    ];
  };
  programs.fish.enable = true;

  flags.toolsPrefix = config.users.users.${username}.home;
}
