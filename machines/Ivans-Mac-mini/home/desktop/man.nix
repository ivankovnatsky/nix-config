{
  # System man instead of nix man-db; fish would otherwise build its caches.
  programs.man = {
    package = null;
    generateCaches = false;
  };
}
