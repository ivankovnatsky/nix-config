{
  config,
  pkgs,
  lib,
  ...
}:
# Original source: https://gist.github.com/antifuchs/10138c4d838a63c0a05e725ccd7bccdd
# Current source: https://github.com/dustinlyons/nixos-config/blob/main/modules/darwin/dock/default.nix

with lib;
let
  cfg = config.local.dock;
  inherit (pkgs) stdenv;
in
{
  options = {
    local.dock = {
      enable = mkOption {
        description = "Enable dock";
        default = stdenv.hostPlatform.isDarwin;
      };

      entries = mkOption {
        description = "Entries on the Dock";
        type =
          with types;
          listOf (submodule {
            options = {
              path = lib.mkOption {
                type = str;
                default = ""; # Path is optional for spacers
              };
              section = lib.mkOption {
                type = str;
                default = "apps";
              };
              options = lib.mkOption {
                type = str;
                default = "";
              };
              type = lib.mkOption {
                type = str;
                default = "";
                description = "Type of the dock item (e.g., app, spacer)";
              };
            };
          });
        readOnly = true;
      };

      username = mkOption {
        description = "Username to apply the dock settings to";
        type = types.str;
      };
    };
  };

  config = mkIf cfg.enable {
    home.activation.dockMgmt = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${config.flags.toolsBin}/dock-mgmt ${pkgs.dockutil}/bin/dockutil ${lib.escapeShellArg (builtins.toJSON cfg.entries)} \
        || echo "dock-mgmt failed, Dock left as is" >&2
    '';
  };
}
