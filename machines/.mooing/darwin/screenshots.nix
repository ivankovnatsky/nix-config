{
  config,
  ...
}:

let
  user = config.system.primaryUser;
  location = "${config.users.users.${user}.home}/Screenshots";
in
{
  system.defaults.screencapture.location = location;

  # nix-darwin only writes the default; screencapture needs the directory.
  system.activationScripts.postActivation.text = ''
    install -d -o ${user} -g staff ${location}
  '';
}
