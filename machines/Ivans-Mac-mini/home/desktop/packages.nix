{ pkgs, ... }:
{
  home.packages = with pkgs; [
    autossh
    genpass
    go-grip
    ssh-to-age
    subs
  ];
}
