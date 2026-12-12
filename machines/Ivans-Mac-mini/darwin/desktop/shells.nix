{
  # tools checks the login shell against /etc/shells, which nix-darwin owns
  # until the cutover.
  environment.shells = [ "/opt/homebrew/bin/fish" ];
}
