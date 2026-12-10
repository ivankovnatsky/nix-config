{
  config,
  lib,
  pkgs,
  ...
}:

{
  programs.go = {
    enable = true;
    env = {
      GOPATH = "${config.flags.toolsPrefix}/.go";
      GO111MODULE = "on";
    };
  };

  # `programs.go.env` only writes the `go env` file (`~/Library/Application
  # Support/go/env`); it does not export `$GOPATH` into the shell. Export it
  # explicitly so `$GOPATH` is available as an environment variable for the
  # user and tooling. (`home.sessionPath` below puts `$GOPATH/bin` on PATH.)
  home.sessionVariables.GOPATH = "${config.flags.toolsPrefix}/.go";

  home.sessionPath = [ "${config.flags.toolsPrefix}/.go/bin" ];

  home.packages = lib.optionals (!config.flags.preferHomebrew) (
    with pkgs;
    [
      gopls
      go-tools
      golangci-lint
      delve
    ]
  );
}
