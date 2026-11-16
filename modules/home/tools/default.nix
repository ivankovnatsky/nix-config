{
  config,
  options,
  lib,
  pkgs,
  inputs,
  ...
}:

with lib;

let
  cfg = config.local.tools;
  # Homebrew-provided runtimes when the machine prefers brew over Nix.
  brewBin = "/opt/homebrew/bin";
  inherit (config.flags) preferHomebrew;

  generatedConfig = {
    paths = {
      bunBin = "${cfg.toolsPrefix}/.bun/bin";
      npmBin = "${cfg.toolsPrefix}/.npm/bin";
      uvBin = "${cfg.toolsPrefix}/.local/bin";
      uvToolDir = "${cfg.toolsPrefix}/.local/share/uv/tools";
      inherit (cfg) goPath;
      goBin = "${cfg.goPath}/bin";
      # Claude CLI always installs to ~/.local/bin (hardcoded in binary, not configurable)
      claudeCli = "${config.home.homeDirectory}/.local/bin/claude";
      bun = if preferHomebrew then brewBin else "${pkgs.bun}/bin";
      uv = if preferHomebrew then brewBin else "${pkgs.uv}/bin";
      nodejs = if preferHomebrew then brewBin else "${pkgs.nodejs}/bin";
      python = "${pkgs.python313}/bin";
    };
  };

  # `pkgs.formats.json` pretty-prints via `jq`, so the deployed file
  # stays human-readable and the tools activation diff shows real
  # line-level changes instead of one squashed line.
  configJson = (pkgs.formats.json { }).generate "tools-config.json" (
    lib.recursiveUpdate generatedConfig cfg.settings
  );

  toolsSections = [
    "bun"
    "npm"
    "uv"
    "go"
    "pi"
    "mcp"
    "curlShell"
    "gitRepos"
    "templates"
    "files"
    "skills"
    "links"
    "brew"
    "flatpak"
    "settingsctl"
  ];
  # Only declared sections are scoped: tools-config deploys into the same
  # state file on mini, and an undeclared section here must not uninstall it.
  # `files`, `templates` and `links` have defaults, so check the definitions
  # rather than `cfg.settings`.
  declaredSections = filter (
    section: any (def: isAttrs def && def ? ${section}) options.local.tools.settings.definitions
  ) toolsSections;
  configuredSections = filter (
    section: cfg.settings.${section} != [ ] && cfg.settings.${section} != { }
  ) declaredSections;
  scopeFlags = concatMapStringsSep " " (
    section: "--scope ${escapeShellArg section}"
  ) declaredSections;
in
{
  options.local.tools = {
    enable = mkEnableOption "native config-based tools management";

    toolsPrefix = mkOption {
      type = types.str;
      default = config.home.homeDirectory;
      description = "Base directory for tool installations (npm, bun, uv). Defaults to home directory.";
    };

    goPath = mkOption {
      type = types.str;
      readOnly = true;
      default = "${cfg.toolsPrefix}/.go";
      defaultText = literalExpression ''"$\{toolsPrefix}/.go"'';
      description = ''
        GOPATH for this user, derived from `toolsPrefix`. Always dotted
        `.go` across machines. Consumed by both this module (for `go
        install` binaries) and `home/go.nix` (for `GOPATH`).
      '';
    };

    settings = mkOption {
      type = types.submodule {
        freeformType = types.attrsOf types.anything;
        options.files = mkOption {
          type = types.listOf (types.attrsOf types.anything);
          default = [ ];
          description = "Files to deploy via the tools binary. Concatenated across modules.";
        };
        options.templates = mkOption {
          type = types.attrsOf (types.attrsOf types.anything);
          default = { };
          description = "Files rendered from data via the tools binary, keyed by template name.";
        };
        options.links = mkOption {
          type = types.listOf (types.attrsOf types.anything);
          default = [ ];
          description = "Symlinks managed via the tools binary. Concatenated across modules.";
        };
      };
      default = { };
      description = "Native tools CLI configuration, serialized as JSON for activation.";
    };
  };

  config = mkIf (cfg.enable && declaredSections != [ ]) {
    # Home-manager activation runs with a sanitized PATH and no shell
    # rc files, so `go install` cannot find `go` or the `git` it
    # invokes to fetch modules. We disable cgo because the only C
    # toolchain we could put on PATH here is Nix's clang-wrapper,
    # which has no macOS SDK library search paths configured — cgo
    # links then fail with `library not found for -lresolv` and
    # similar. Pure-Go binaries are sufficient for the packages we
    # actually install (rclone, etc.).
    home.activation.manageTools = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      # settingsctl derives its state dir from SUDO_USER, which is root here.
      unset SUDO_USER SUDO_UID SUDO_GID SUDO_COMMAND
      ${lib.optionalString (lib.elem "go" configuredSections) ''
        export PATH="${if preferHomebrew then brewBin else "${pkgs.go}/bin:${pkgs.git}/bin"}:$PATH"
        export CGO_ENABLED=0
      ''}
      ${lib.optionalString (lib.elem "flatpak" declaredSections) ''
        export PATH="${pkgs.flatpak}/bin:$PATH"
      ''}
      ${inputs.tools.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/tools \
        deploy \
        --approve \
        ${scopeFlags} \
        --config ${configJson}
    '';
  };
}
