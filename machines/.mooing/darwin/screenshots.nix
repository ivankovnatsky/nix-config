{
  config,
  lib,
  ...
}:

let
  user = config.system.primaryUser;
  location = "${config.users.users.${user}.home}/Screenshots";
  dir = lib.escapeShellArg location;
in
{
  system.defaults.screencapture.location = location;

  # nix-darwin only writes the default; screencapture needs the directory.
  system.activationScripts.postActivation.text = ''
    [ -d ${dir} ] || install -d -o ${lib.escapeShellArg user} -g staff ${dir}
  '';
}
