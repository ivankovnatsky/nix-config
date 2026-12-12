{ config, ... }:
{
  flags.toolsPrefix = config.flags.externalStoragePath;
}
