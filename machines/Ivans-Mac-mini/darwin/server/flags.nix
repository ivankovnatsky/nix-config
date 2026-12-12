{ config, ... }:
{
  device = {
    name = "mac";
    type = "server";
  };
  inventory.machineBindAddress = "0.0.0.0";
  inventory.machineLocalAddress = "127.0.0.1";
  flags.toolsPrefix = config.flags.externalStoragePath;
  flags.packagesFromTools = true;
  flags.gnupgFromTools = true;
}
