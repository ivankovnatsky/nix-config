# nix-homebrew's shell integration, for a Mac whose Homebrew it no longer sets up.
let
  brew = "/opt/homebrew/bin/brew";
in
{
  programs.bash.interactiveShellInit = ''
    [ -x ${brew} ] && eval "$(${brew} shellenv 2>/dev/null)"
  '';
  programs.zsh.interactiveShellInit = ''
    [ -x ${brew} ] && eval "$(${brew} shellenv 2>/dev/null)"
  '';
  programs.fish.interactiveShellInit = ''
    test -x ${brew}; and ${brew} shellenv 2>/dev/null | source
  '';
}
