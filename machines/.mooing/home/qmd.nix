{
  config,
  lib,
  pkgs,
  ...
}:
let
  home = config.home.homeDirectory;
  # Same node local.tools installs qmd with; its native modules need it.
  nodeBin = if config.flags.preferHomebrew then "/opt/homebrew/bin" else "${pkgs.nodejs}/bin";

  # Collections to keep indexed: name -> path and context.
  collections = {
    notes = {
      path = "${home}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes";
      context = "Notes vault";
    };
  };

  addMissing = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (name: c: ''
      if ! qmd ls ${name} >/dev/null 2>&1; then
        qmd collection add ${lib.escapeShellArg c.path} --name ${name}
        qmd context add qmd://${name} ${lib.escapeShellArg c.context}
      fi
    '') collections
  );
in
{
  # Index lives in ~/.config/qmd and ~/.cache/qmd. Runs at :30, after
  # brctl-download-notes (:00) pulls the vault down from iCloud.
  local.launchd.services.qmd-update = {
    enable = true;
    runAtLoad = true;
    keepAlive = false;
    environment.PATH = "${config.local.tools.toolsPrefix}/.npm/bin:${nodeBin}:/usr/bin:/bin";
    preStart = addMissing;
    command = "/bin/bash -c 'qmd update && qmd embed && qmd cleanup'";

    extraServiceConfig = {
      StartCalendarInterval = {
        Minute = 30;
      };
    };
  };
}
