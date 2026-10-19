{ config, pkgs, ... }:

let
  # Macterm loads this file after the Ghostty config; keys here win.
  # Terminal font, same as kitty (home/kitty) and muxy (home/muxy).
  ghosttyConf = pkgs.writeText "macterm-config.ghostty" ''
    font-family = ${config.flags.fontGeneral}
    font-size = 13
    # kitty: adjust_line_height 110%
    adjust-cell-height = 10%
    # Themes: kitty dark (home/kitty, muxy dark_theme) and GitHub Light
    theme = dark:Kitty Default,light:GitHub Light Default
    # kitty: copy_on_select yes
    copy-on-select = clipboard
    # kitty: cursor_blink_interval 0
    cursor-style-blink = false
    # kitty: window_padding_width 8 (Macterm default 16)
    window-padding-x = 8
    window-padding-y = 8
    # kitty: launch_tab --cwd=current (Macterm default false)
    tab-inherit-working-directory = true
    mouse-hide-while-typing = true
  '';
in
{
  # Macterm forces background-opacity from its own setting (default 0.8);
  # Ghostty config can't override it. 1 = solid background.
  # Keys: Macterm/App/Preferences.swift upstream.
  targets.darwin.defaults."com.thdxg.macterm" = {
    "macterm.window.opacity" = 1.0;
    # Settings "Show toolbar" off
    "macterm.window.hideTitleBar" = true;
    # always | when_multiple | hidden
    "macterm.toolbar.tabSwitcherVisibility" = "hidden";
    # Settings "Enable password manager" off
    "macterm.passwords.offerToSave" = false;
  };

  local.tools.settings.files = [
    {
      source = "${ghosttyConf}";
      target = "${config.home.homeDirectory}/.config/macterm/config.ghostty";
      mode = "0644";
    }
  ];
}
