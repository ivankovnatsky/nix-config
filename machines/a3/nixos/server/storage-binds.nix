let
  bindFromStorage = path: {
    name = path;
    value = {
      device = "/storage/data/system${path}";
      fsType = "none";
      options = [ "bind" ];
      depends = [ "/storage" ];
    };
  };
in
{
  fileSystems = builtins.listToAttrs (
    map bindFromStorage [
      "/home/ivan"
      "/var/lib/tailscale"
    ]
  );
}
