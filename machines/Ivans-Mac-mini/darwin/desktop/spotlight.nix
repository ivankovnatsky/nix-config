{
  system.defaults.CustomUserPreferences."com.apple.Spotlight"."NSStatusItem VisibleCC Item-0" = false;

  # Spotlight on `/nix` is pure waste — the store is immutable and never
  # user-searched, but the index can grow to >1G under `.Spotlight-V100`.
  # `mdutil -i off /nix` returns "unknown indexing state" (Spotlight does not
  # track the volume), so use the documented `.metadata_never_index` marker
  # file at the volume root instead — Spotlight respects it unconditionally
  # and it survives reboots.
  system.activationScripts.postActivation.text = ''
    printf "disabling spotlight on /nix... "
    touch /nix/.metadata_never_index
    rm -rf /nix/.Spotlight-V100
    echo "ok"

    # The Spotlight menu bar item lives in ControlCenter, which reads the
    # default only at launch; restart it once per value change.
    stamp=/var/db/nix-darwin-spotlight-menubar
    if [ "$(cat "$stamp" 2>&1)" != hidden ]; then
      killall ControlCenter
      echo hidden > "$stamp"
    fi
  '';
}
