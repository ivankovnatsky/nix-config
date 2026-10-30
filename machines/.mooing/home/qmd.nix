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

  # Collections to keep indexed: name -> { path; context (optional); }.
  # Added on first run; qmd update skips unchanged ones.
  collections = {
    notes = {
      path = "${home}/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes";
      context = "Notes vault";
    };
  };

  addMissing = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (name: c: ''
      if ! qmd collection show ${name} >/dev/null 2>&1; then
        qmd collection add ${lib.escapeShellArg c.path} --name ${name}
        ${lib.optionalString (
          c ? context
        ) "qmd context add qmd://${name} ${lib.escapeShellArg c.context}"}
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
    # No `qmd cleanup`: on 2.8.3 it permanently drops docs that a run with
    # the vault path missing marked inactive (tobi/qmd#989).
    command = "/bin/bash -c 'qmd update && qmd embed'";

    extraServiceConfig = {
      StartCalendarInterval = {
        Minute = 30;
      };
    };
  };
}
