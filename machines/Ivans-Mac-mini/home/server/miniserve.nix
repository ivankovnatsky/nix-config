{
  config,
  pkgs,
  ...
}:

{
  sops.templates."miniserve-auth" = {
    content = ''
      ${config.sops.placeholder.miniserve-username}:${config.sops.placeholder.miniserve-password}
    '';
  };

  local.launchd.services.miniserve = {
    enable = true;
    waitForPath = config.flags.externalStoragePath;
    waitForSecrets = true;
    command = ''
      ${pkgs.miniserve}/bin/miniserve \
        --interfaces 127.0.0.1 \
        --interfaces ::1 \
        --interfaces ${config.inventory.machineBindAddress} \
        --auth-file ${config.sops.templates."miniserve-auth".path} \
        --upload-files /Backup/Machines \
        --mkdir \
        --on-duplicate-files rename \
        ${config.flags.externalStoragePath}
    '';
  };
}
