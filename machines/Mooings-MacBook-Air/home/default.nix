{ ... }:

{
  imports = [
    # Unison ~/Notes bridge off for now; nixvim.nix points at the iCloud vault.
    # ../../../darwin/unison.nix
    ../../../home/amethyst
    ../../../home/atuin.nix
    ../../../home/bat.nix
    ../../../home/brctl.nix
    ../../../home/btop.nix
    ../../../home/carapace.nix
    ../../../home/claude-settings.nix
    ../../../home/direnv.nix
    ../../../home/firefox-darwin.nix
    ../../../home/fish.nix
    ../../../home/flags.nix
    ../../../home/fzf.nix
    ../../../home/git
    ../../../home/go.nix
    ../../../home/gpg-darwin-defaults.nix
    ../../../home/gpg.nix
    ../../../home/grok.nix
    ../../../home/gwq.nix
    ../../../home/hammerspoon
    ../../../home/hammerspoon/defaults.nix
    ../../../home/hammerspoon/menubar.nix
    ../../../home/hammerspoon/sysstats.nix
    ../../../home/home-session-vars.nix
    ../../../home/kitty
    ../../../home/lsd.nix
    ../../../home/mac-mouse-fix.nix
    ../../../home/mpv.nix
    ../../../home/muxy
    # ../../../home/nix-registry.nix
    ../../../home/nixvim
    ../../../home/nixvim.nix
    ../../../home/nixvim/plugins/gpg-nvim
    # ../../../home/notifications.nix
    ../../../home/npm.nix
    ../../../home/nushell.nix
    ../../../home/packages-darwin.nix
    ../../../home/packages-local.nix
    ../../../home/packages-overlays.nix
    ../../../home/packages.nix
    ../../../home/parallel.nix
    ../../../home/quit-mac-mouse-fix.nix
    ../../../home/ranger.nix
    ../../../home/rebuild-diff.nix
    ../../../home/safari.nix
    ../../../home/ssh.nix
    ../../../home/starship
    ../../../home/summarize.nix
    # FIXME: Needs sops secrets (syncthing-devices); re-enable with sops.
    # ../../../home/syncthing-mgmt.nix
    ../../../home/syncthing.nix
    ../../../home/taskforge.nix
    ../../../home/terminal-app.nix
    ../../../home/tmux.nix
    ../../../home/tools.nix
    ../../../home/treefmt.nix
    ../../../home/xattr.nix
    ../../../home/z-lua.nix
    ../../../home/zsh.nix
    ../../../modules/flags
    ../../../modules/home/agent-sessions
    ../../../modules/home/dock
    ../../../modules/home/launchd
    ../../../modules/home/nextdns-mgmt
    ../../../modules/home/qmd
    # ../../../modules/home/notifications
    ../../../modules/home/reposync
    ../../../modules/home/settings-daemon
    ../../../modules/home/syncthing-mgmt
    ../../../modules/home/tools
    # ../../../modules/home/unison
    ../../../modules/inventory
    ../../.mooing/home/antigravity.nix
    ../../.mooing/home/aws-sso.nix
    ../../.mooing/home/bitwarden.nix
    ../../.mooing/home/dock.nix
    ../../.mooing/home/firefox.nix
    ../../.mooing/home/flags.nix
    ../../.mooing/home/gh.nix
    ../../.mooing/home/ghorg.nix
    ../../.mooing/home/git.nix
    ../../.mooing/home/homebrew-packages.nix
    ../../.mooing/home/kitty.nix
    ../../.mooing/home/man.nix
    ../../.mooing/home/mise.nix
    ../../.mooing/home/nextdns
    ../../.mooing/home/nixvim.nix
    ../../.mooing/home/packages.nix
    ../../.mooing/home/pi.nix
    ../../.mooing/home/piper.nix
    ../../.mooing/home/qmd.nix
    ../../.mooing/home/rbw.nix
    ../../.mooing/home/reposync.nix
    # FIXME: nix-config only for now; later consider Discord failure
    # notifications and Forgejo repos (home, notes) via sops.
    ../../.mooing/home/settings-daemon.nix
    ../../.mooing/home/skills.nix
    ../../.mooing/home/sops.nix
    ../../.mooing/home/supertonic.nix
    ../../.mooing/home/taskforge.nix
  ];
}
