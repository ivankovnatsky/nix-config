{
  config,
  pkgs,
  ...
}:

let
  homePath = config.home.homeDirectory;

  # Grok CLI config. The npm postinstall sets `installer` and grok may write
  # the file itself, so deploy a real copy instead of a store symlink.
  # See: https://github.com/xai-org/grok-build/blob/main/crates/codegen/xai-grok-pager/docs/user-guide/05-configuration.md
  grokConfig = {
    cli = {
      installer = "npm";
      # Updates come from the tools npm deploy. Unset, grok writes `true`.
      auto_update = false;
    };
    features = {
      telemetry = false;
    };
    ui = {
      # Scrollback-native rendering.
      screen_mode = "minimal";
      permission_mode = "always-approve";
    };
    # Written by grok on first run; keep so deploys don't drop them.
    marketplace = {
      official_marketplace_auto_installed = true;
      default_skills_installs_purged = true;
      sources = [
        {
          name = "xAI Official";
          git = "https://github.com/xai-org/plugin-marketplace.git";
        }
      ];
    };
  };

  grokConfigToml = (pkgs.formats.toml { }).generate "grok-config.toml" grokConfig;
in
{
  local.tools.settings.files = [
    {
      source = "${grokConfigToml}";
      target = "${homePath}/.grok/config.toml";
      mode = "0644";
    }
  ];
}
