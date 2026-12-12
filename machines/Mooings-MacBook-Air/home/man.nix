{ ... }:
{
  # stateVersion 26.05+ uses the system man on darwin (package = null), so
  # fish's default cache generation has nothing to do.
  programs.man.generateCaches = false;
}
