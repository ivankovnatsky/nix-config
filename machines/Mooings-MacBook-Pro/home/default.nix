{ lib, ... }:

{
  imports = [
    ../../../darwin/unison.nix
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
    ../../../home/gpg.nix
    ../../../home/gwq.nix
    ../../../home/hammerspoon
    ../../../home/home-session-vars.nix
    ../../../home/kitty
    ../../../home/lsd.nix
    ../../../home/mpv.nix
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
    ../../../home/ranger.nix
    ../../../home/rebuild-diff.nix
    ../../../home/safari.nix
    ../../../home/ssh.nix
    ../../../home/starship
    ../../../home/summarize.nix
    # FIXME: Needs sops secrets (syncthing-devices); re-enable with sops.
    # ../../../home/syncthing-mgmt.nix
    ../../../home/syncthing.nix
    ../../../home/tmux.nix
    ../../../home/tools.nix
    ../../../home/treefmt.nix
    ../../../home/xattr.nix
    ../../../home/z-lua.nix
    ../../../home/zsh.nix
    ../../../modules/flags
    ../../../modules/home/dock
    ../../../modules/home/launchd
    ../../../modules/home/nextdns-mgmt
    # ../../../modules/home/notifications
    ../../../modules/home/reposync
    ../../../modules/home/settings-daemon
    ../../../modules/home/syncthing-mgmt
    ../../../modules/home/tools
    ../../../modules/home/unison
    ../../../modules/inventory
    ./aws-sso.nix
    ./dock.nix
    ./firefox.nix
    ./ghorg.nix
    ./git.nix
    ./nextdns
    ./packages.nix
    ./rbw.nix
    ./flags.nix
    # FIXME: Needs sops secrets (discord webhook, forgejo domain/user);
    # re-enable with sops.
    # ./reposync.nix
    ./settings-daemon.nix
  ];

  # FIXME: Re-enable once GitHub auth for this identity is sorted out.
  # Disables the interactive `gh auth login` prompt from home/git.
  home.activation.ghAuth = lib.mkForce (lib.hm.dag.entryAfter [ "writeBoundary" ] "");

  # stateVersion 26.05+ uses the system man on darwin (package = null), so
  # fish's default cache generation has nothing to do.
  programs.man.generateCaches = false;

  # No Unison bridge to ~/Notes on this machine; use the Obsidian iCloud vault
  # directly.
  programs.nixvim.plugins.obsidian.settings.workspaces = lib.mkForce [
    {
      name = "Notes";
      path = "~/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes";
    }
  ];
}
