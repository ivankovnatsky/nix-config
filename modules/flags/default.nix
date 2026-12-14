{ lib, config, ... }:

with lib;
{
  options.device = {
    name = mkOption {
      type = types.enum [
        "desktop"
        "mac"
      ];
      description = "Name of device";
      default = "desktop";
    };

    type = mkOption {
      type = types.enum [
        "desktop"
        "laptop"
        "server"
      ];
      description = "Type of device";
      default = "laptop";
    };

    hasBuiltinDisplay = mkOption {
      type = types.bool;
      default = config.device.type == "laptop";
      defaultText = literalExpression ''config.device.type == "laptop"'';
      description = "Whether the machine has a built-in display.";
    };

    monitorName = mkOption {
      type = types.enum [
        "DP-1"
        "DP-2"
        "DP-3"
      ];
      description = "Monitor name in Sway";
      default = "DP-1";
    };

    graphicsEnv = mkOption {
      type = types.enum [
        "xorg"
        "wayland"
      ];
      default = "wayland";
    };

    videoDriver = mkOption {
      type = types.enum [
        "amdgpu"
        "nvidia"
        "intel"
        "modesetting"
      ];
      default = "modesetting";
    };

    xorgDpi = mkOption {
      type = types.enum [
        192
        142
      ];
      default = 142;
    };
  };

  options.flags = {
    purpose = mkOption {
      type = types.enum [
        "home"
        "work"
      ];
      description = "Purpose of device";
      default = "home";
    };

    editor = mkOption {
      type = types.enum [
        "vim"
        "nvim"
      ];
      description = "Editor to use";
      default = "nvim";
    };

    editorName = mkOption {
      type = types.str;
      description = "Editor display name";
      default = "neovim";
    };

    fontGeneral = mkOption {
      type = types.str;
      default = "Hack Nerd Font";
    };

    fontMono = mkOption {
      type = types.str;
      default = "Hack Nerd Font Mono";
    };

    enableFishShell = mkOption {
      type = types.bool;
      description = "Enable fish shell";
      default = false;
    };

    git = {
      userName = mkOption {
        type = types.str;
        description = "Git user name";
        default = "Ivan Kovnatsky";
      };

      userEmail = mkOption {
        type = types.str;
        description = "Git user email";
        default = "75213+ivankovnatsky@users.noreply.github.com";
      };
    };

    homeWorkPath = mkOption {
      type = types.str;
      description = "Base path for work directories (git sources, password store, etc.)";
      # Resolves to /home/<user> on Linux and /Users/<user> on Darwin via
      # home-manager; falls back to "~" in system-eval contexts where it's unused.
      default = attrByPath [ "home" "homeDirectory" ] "~" config;
    };

    toolsPrefix = mkOption {
      type = types.str;
      description = "Base directory of user-level npm, bun, uv and Go installs (.npm, .bun, .local, .go)";
      default = attrByPath [ "home" "homeDirectory" ] "~" config;
    };

    toolsBin = mkOption {
      type = types.str;
      description = "Directory where tools-config installs the tools repo programs and scripts (uv tool bin dir)";
      default = "${config.flags.toolsPrefix}/.local/bin";
      defaultText = literalExpression ''"''${config.flags.toolsPrefix}/.local/bin"'';
    };
  };
}
