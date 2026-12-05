{ pkgs, ... }:

{
  home.packages = with pkgs; [
    arr-mgmt
    asusrouter-cli
    backup-home
    beszel-mgmt
    claude-statusline
    cleanup-home
    diff-deep
    dns
    eat
    find-grep
    firefox-selecttab
    forgejo-mgmt
    gh-notifications
    gh-pr
    ghq-cd
    git-restore
    go-lint-wrapper
    gpg-edit
    gpg-pass
    gwq-merge
    homelab
    image-meta
    jellyfin-mgmt
    nextdns-mgmt
    nix-gc
    nix-generate-sha
    nix-sort-imports
    nvim-edit-staged
    nvim-find-edit
    path-copy
    ps-top
    (runCommand "reboot-host" { } ''
      mkdir -p $out/bin
      ln -s ${reboot}/bin/reboot $out/bin/reboot-host
    '')
    rebuild
    reposync
    settingsctl
    statix-wrapper
    syncthing-mgmt
    tac
    tasks-cli
    tmux-attach
    torrent-dl
    turnoff
    youtube
  ];
}
