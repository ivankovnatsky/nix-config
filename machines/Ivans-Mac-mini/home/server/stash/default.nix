{
  config,
  pkgs,
  ...
}:

let
  storagePath = config.flags.externalStoragePath;
  dataDir = "${storagePath}/.stash";
  stashDir = "${storagePath}/Stash";

  # TODO:
  # - Hide sidebar in options permanently
  #   See: https://github.com/stashapp/stash/issues/2879

  # Template path (all substitutions happen at runtime to avoid secrets in /nix/store)
  stashConfigTemplate = ../../../../../templates/stash-config.yml;

  # Generate stash paths YAML for single directory
  stashPathsYaml = ''
    - excludeimage: false
      excludevideo: false
      path: ${stashDir}'';
in
{
  sops.secrets = {
    stash-username = {
      key = "stash/username";
    };
    stash-password = {
      key = "stash/password";
    };
  };

  local.launchd.services.stash = {
    enable = true;
    waitForPath = stashDir;
    waitForSecrets = true;
    inherit dataDir;
    extraDirs = [
      "${dataDir}/logs"
      "${dataDir}/config"
      "${dataDir}/generated"
      "${dataDir}/cache"
      "${dataDir}/blobs"
      "${dataDir}/metadata"
    ];
    preStart = ''
      export PATH="/opt/homebrew/bin:$PATH"

      if [ -f "${dataDir}/config/config.yml" ]; then
        cp "${dataDir}/config/config.yml" "${dataDir}/config/config.yml.backup.$(date +%Y%m%d-%H%M%S)"
      fi

      # Read secrets from sops-decrypted files at runtime
      STASH_USERNAME=$(cat ${config.sops.secrets.stash-username.path})
      STASH_PASSWORD=$(cat ${config.sops.secrets.stash-password.path})

      # Stash bcrypt-compares the login against config `password`, so a
      # plaintext secret can never match. Hash it here unless it already is
      # a bcrypt hash. htpasswd emits $2y$; Go's bcrypt accepts any 2x minor.
      case "$STASH_PASSWORD" in
        '$2'[aby]'$'*) ;;
        *) STASH_PASSWORD=$(/usr/sbin/htpasswd -nbBC 10 "" "$STASH_PASSWORD" | cut -d: -f2 | tr -d '\n') ;;
      esac

      # Generate stash paths section
      STASH_PATHS=$(cat <<'STASH_PATHS_EOF'
      ${stashPathsYaml}
      STASH_PATHS_EOF
      )

      # Substitute all values from template (keeps secrets out of /nix/store)
      sed -e "s|@dataDir@|${dataDir}|g" \
          -e "s|@host@|${config.inventory.machineBindAddress}|g" \
          -e "s|@port@|9999|g" \
          -e "s|@username@|$STASH_USERNAME|g" \
          -e "s|@password@|$STASH_PASSWORD|g" \
          -e "/@stashPaths@/r /dev/stdin" \
          -e "/@stashPaths@/d" \
          ${stashConfigTemplate} <<< "$STASH_PATHS" > ${dataDir}/config/config.yml

      chmod 600 ${dataDir}/config/config.yml
    '';
    # Wrap stash in script(1) so its stdio attaches to a pty. Stash detects
    # this and suppresses the macOS menubar (systray) icon it would otherwise
    # add when stdio points at regular files (the launchd log paths). Stash
    # exposes no config flag for this, so the pty wrapper is the only switch.
    command = ''
      script -q /dev/null ${pkgs.stash}/bin/stash --config ${dataDir}/config/config.yml
    '';
  };
}
