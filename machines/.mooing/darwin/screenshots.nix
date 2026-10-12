{
  config,
  ...
}:

let
  user = config.system.primaryUser;
in
{
  system.defaults.screencapture.location = "${config.users.users.${user}.home}/Screenshots";

  # nix-darwin only writes the default; screencapture needs the directory.
  home-manager.users.${user}.home.file."Screenshots/.keep".text = ''
    keep
  '';
}
