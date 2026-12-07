{
  # tools applies the list; nix-darwin homebrew and nix-homebrew are off on the laptops.
  local.tools.settings.brew = import ../brew-list.nix;
}
