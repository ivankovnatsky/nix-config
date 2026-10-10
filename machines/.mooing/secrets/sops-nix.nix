{
  # sops-nix: secrets for the Mooing machines only (separate identity); see the
  # machines/.mooing rule in .sops.yaml.
  sops.defaultSopsFile = ./default.yaml;
}
