{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.local.qmd;
  # Same node local.tools installs qmd with; its native modules need it.
  nodeBin = if config.flags.preferHomebrew then "/opt/homebrew/bin" else "${pkgs.nodejs}/bin";

  # Re-adds a collection whose configured path changed; qmd has no path update.
  syncCollections = concatStringsSep "\n" (
    mapAttrsToList (name: c: ''
      current=$(qmd collection show ${name} 2>&1 | sed -n 's/^ *Path: *//p')
      # qmd stores the realpath; compare against it or a symlinked path re-adds every run.
      want=$(realpath -q ${escapeShellArg c.path} || echo ${escapeShellArg c.path})
      if [ "$current" != "$want" ]; then
        if [ -n "$current" ]; then qmd collection remove ${name}; fi
        qmd collection add ${escapeShellArg c.path} --name ${name}
        ${optionalString (c.context != null) "qmd context add qmd://${name} ${escapeShellArg c.context}"}
      fi
    '') cfg.collections
  );

  # qmd pins the models it resolves into index.yml (config beats QMD_*_MODEL
  # env vars) and rewrites the block only when a key is missing or differs, so
  # set the configured keys in it, in one perl write; other keys stay.
  modelLines = concatStrings (
    mapAttrsToList (k: v: optionalString (v != null) "  ${k}: ${v}\n") cfg.models
  );
  syncModels = optionalString (modelLines != "") ''
    index="''${XDG_CONFIG_HOME:-$HOME/.config}/qmd/index.yml"
    if [ -f "$index" ]; then
      QMD_MODELS=${escapeShellArg modelLines} /usr/bin/perl -0pi -e '
        my $m = $ENV{QMD_MODELS};
        for my $k ($m =~ /^  (\w+):/mg) { 1 while s/^(models:\n(?:[ \t]+.*\n)*?)  \Q$k\E:.*\n/$1/m }
        s/^models:\n/models:\n$m/m or $_ .= "models:\n$m";
      ' "$index"
    fi
  '';
in
{
  options.local.qmd = {
    enable = mkEnableOption "qmd markdown search with an hourly index refresh";

    collections = mkOption {
      type = types.attrsOf (
        types.submodule {
          options = {
            path = mkOption {
              type = types.str;
              description = "Directory to index.";
            };
            context = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Context string attached to qmd://<name>.";
            };
          };
        }
      );
      default = { };
      description = "Collections added on first run; qmd update skips unchanged ones.";
    };

    cacheDir = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "/Volumes/Storage/.cache/qmd";
      description = ''
        Where ~/.cache/qmd (index and ~2.3 GB of GGUF models) should live.
        qmd only honours XDG_CACHE_HOME, so this symlinks the dir instead.
      '';
    };

    models = genAttrs [ "embed" "generate" "rerank" ] (
      kind:
      mkOption {
        type = types.nullOr types.str;
        default = null;
        example = "hf:<owner>/<repo>/<file>.gguf";
        description = "qmd ${kind} model URI; null keeps qmd's default.";
      }
    );

    waitForPath = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Path the update job waits for, e.g. an external volume.";
    };
  };

  config = mkIf cfg.enable {
    local.tools.settings.npm.packages."@tobilu/qmd" = { };

    home.file.".cache/qmd" = mkIf (cfg.cacheDir != null) {
      source = config.lib.file.mkOutOfStoreSymlink cfg.cacheDir;
    };

    local.launchd.services.qmd-update = {
      enable = true;
      runAtLoad = true;
      keepAlive = false;
      inherit (cfg) waitForPath;
      dataDir = cfg.cacheDir;
      environment.PATH = "${config.local.tools.toolsPrefix}/.npm/bin:${nodeBin}:/usr/bin:/bin";
      preStart = syncCollections + syncModels;
      # No `qmd cleanup`: on 2.8.3 it permanently drops docs that a run with
      # the vault path missing marked inactive (tobi/qmd#989).
      command = "/bin/bash -c 'qmd update && qmd embed'";

      extraServiceConfig = {
        StartCalendarInterval = {
          Minute = 30;
        };
      };
    };
  };
}
