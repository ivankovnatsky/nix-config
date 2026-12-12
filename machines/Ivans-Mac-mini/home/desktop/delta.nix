# tools-config installs delta via brew on mini: keep home/git's delta settings,
# call delta from PATH.
{ config, lib, ... }:
{
  programs.delta.enable = lib.mkForce false;

  programs.git.iniContent = {
    delta = config.programs.delta.options;
    pager.blame = "delta";
    interactive.diffFilter = "delta --color-only";
  };
}
