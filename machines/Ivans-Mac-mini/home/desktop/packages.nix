{ pkgs, ... }:
{
  home.packages = with pkgs; [
    genpass
    go-grip
    subs
  ];
}
