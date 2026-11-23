{
  lib,
  ...
}:

# Override nix-darwin's default behavior of restarting Dock when system.defaults.dock.* changes
# This prevents the flickering/disruption during darwin-rebuild
# We wrap killall to ignore Dock restart requests

{
  system.activationScripts.preActivation.text = lib.mkBefore ''
        # Create a wrapper for killall that ignores Dock
        REAL_KILLALL="$(command -v killall)"
        export REAL_KILLALL
        NO_DOCK_RESTART_DIR="$(mktemp -d -t nix-darwin-no-dock-restart.XXXXXX)"
        cat > "$NO_DOCK_RESTART_DIR/killall" <<'EOF'
    #!/bin/bash
    # Filter out Dock from killall commands during activation
    if [[ "$*" == *"Dock"* ]]; then
      echo >&2 "Dock defaults applied (restart skipped to avoid flickering)"
      exit 0
    else
      exec "$REAL_KILLALL" "$@"
    fi
    EOF
        chmod +x "$NO_DOCK_RESTART_DIR/killall"
        export PATH="$NO_DOCK_RESTART_DIR:$PATH"
  '';

  system.activationScripts.postActivation.text = lib.mkAfter ''
    # Clean up the wrapper
    if [ -n "''${NO_DOCK_RESTART_DIR:-}" ]; then
      export PATH="''${PATH#"$NO_DOCK_RESTART_DIR:"}"
      rm -rf "$NO_DOCK_RESTART_DIR"
    fi
  '';
}
