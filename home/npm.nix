{ config, ... }:
{
  home.file = {
    ".npmrc".text = ''
      prefix=${config.flags.toolsPrefix}/.npm
      cache=${config.flags.toolsPrefix}/.npm-cache
    '';
  };
}
