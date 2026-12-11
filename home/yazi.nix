{ config, pkgs, ... }:
{
  programs.yazi = {
    enable = true;
    shellWrapperName = "yy";

    plugins = {
      inherit (pkgs.yaziPlugins) piper;
    };

    settings = {
      # ratio = [ parent, current, preview ]; middle = current dir listing.
      mgr.ratio = [
        1
        2
        4
      ];

      plugin.prepend_previewers =
        map
          (ext: {
            url = "*.${ext}";
            run = ''piper -- ${config.flags.toolsBin}/yazi-gpg-preview "$1"'';
          })
          [
            "gpg"
            "pgp"
            "asc"
          ];
    };
  };
}
