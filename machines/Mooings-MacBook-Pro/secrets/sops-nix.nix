{
  # sops-nix: secrets for this machine only (separate identity). Encrypted for
  # this machine's host key; see the Mooings-MacBook-Pro rule in .sops.yaml.
  sops.defaultSopsFile = ./default.yaml;
}
