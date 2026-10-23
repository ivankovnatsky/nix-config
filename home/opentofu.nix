{ config, lib, ... }:

let
  pluginCacheDir = "${config.flags.externalStoragePath}/.opentofu/plugin-cache";
in
{
  # Guarded so an unmounted volume doesn't get shadowed by a dir on the root disk.
  home.activation.createOpentofuPluginCache = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -d "${config.flags.externalStoragePath}" ]; then
      $DRY_RUN_CMD mkdir -p "${pluginCacheDir}"
    fi
  '';

  home.file = {
    ".tofurc" = {
      # https://opentofu.org/docs/cli/config/config-file/
      text = ''
        plugin_cache_dir = "${pluginCacheDir}"
        plugin_cache_may_break_dependency_lock_file = true
        disable_checkpoint = true
      '';
    };
  };
}
