# tools-config owns direnv.toml; nix-direnv's `use flake` cache stays with nix.
{ pkgs, ... }:
{
  xdg.configFile."direnv/lib/hm-nix-direnv.sh".source =
    "${pkgs.nix-direnv}/share/nix-direnv/direnvrc";
}
