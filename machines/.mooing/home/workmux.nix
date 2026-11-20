{
  config,
  pkgs,
  ...
}:

let
  # Options and defaults: `workmux config reference`,
  # https://workmux.dev/guide/configuration/
  # Unset, workmux prompts on first run and writes the file itself, so
  # deploy a real copy instead of a store symlink.
  workmuxConfig = {
    nerdfont = true;
  };
in
{
  local.tools.settings.files = [
    {
      source = "${(pkgs.formats.yaml { }).generate "workmux-config.yaml" workmuxConfig}";
      target = "${config.home.homeDirectory}/.config/workmux/config.yaml";
      mode = "0644";
    }
  ];
}
