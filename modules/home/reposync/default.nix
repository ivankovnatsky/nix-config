{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.local.services.reposync;

  repoSubmodule = types.submodule {
    options = {
      name = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Display name for logs (defaults to basename of path)";
      };

      path = mkOption {
        type = types.str;
        description = "Absolute path to the local git repository";
      };

      gitDir = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = ''
          Git dir kept outside `path`, which is then only the work tree:
          no `.git` is written there. For a work tree inside a file-sync
          folder (iCloud Drive) that must not hold a `.git`. By hand, run
          `git --git-dir <gitDir>`; core.worktree is enforced. Requires
          `remoteUrl = null` (use `bundleFile` to share it).
        '';
      };

      remote = mkOption {
        type = types.str;
        default = "origin";
        description = "Git remote name to sync with";
      };

      remoteUrl = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = ''
          URL template for the git remote (use @domain@ and @username@ for
          runtime substitution). `null` makes the repo local-only: it is
          still created with `git init` and gets `identity` and `gitignore`
          enforced, but no remote is configured and nothing is fetched,
          pulled or pushed. Commits are yours to make by hand.
        '';
      };

      bundleFile = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = ''
          Git bundle used as the remote, for repos shared through a
          file-sync folder (iCloud Drive). Requires `remoteUrl = null`.
          Pull is ff-only and never overwrites files not in git; the bundle
          is rewritten only when the local branch is ahead of it. On a
          fresh host, check the branch out by hand once.
        '';
      };

      gitignore = mkOption {
        type = types.nullOr (types.listOf types.str);
        default = null;
        description = ''
          Lines written to `<path>/.gitignore` (`<gitDir>/info/exclude`
          when `gitDir` is set), enforced on every run (the
          file is rewritten whenever its content drifts). `[ "*" ]` ignores
          everything, so nothing is tracked until it is force-added with
          `git add -f <path>` — the point being a repo over a directory like
          $HOME that is mostly not worth versioning. `null` leaves any
          existing `.gitignore` alone.
        '';
      };

      branch = mkOption {
        type = types.str;
        default = "main";
        description = "Branch to sync";
      };

      prune = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Pass --prune to git fetch for this repo. Removes stale
          remote-tracking refs that would otherwise block fetches with
          "some local refs could not be updated". Useful for one-way
          mirrors of upstream repos with churning branches.
        '';
      };

      syncMode = mkOption {
        type = types.enum [
          "pull-push"
          "push-only"
          "pull-only"
        ];
        default = "pull-push";
        description = ''
          Sync mode for this repository. Use "push-only" for iCloud-backed
          working copies that should publish local commits without pulling.
          Use "pull-only" for repos that should only fetch upstream changes.
        '';
      };

      autoStage = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Run `git add --all` before fetch/pull so untracked or modified
          working-tree files don't block the ff-only pull (incoming
          commits touching the same paths would otherwise refuse to
          merge with "untracked working tree files would be
          overwritten"). Does NOT commit. Intended for repos whose
          working tree is also written to by an external sync mechanism
          (e.g. Unison mirroring into the same path on multiple hosts).
          Only runs when HEAD is on the configured branch.
        '';
      };

      identity = mkOption {
        type = types.nullOr (
          types.submodule {
            options = {
              name = mkOption {
                type = types.str;
                description = "user.name to enforce repo-locally (supports @domain@/@username@)";
              };
              email = mkOption {
                type = types.str;
                description = "user.email to enforce repo-locally (supports @domain@/@username@)";
              };
              signingKey = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "user.signingKey to enforce repo-locally (supports @domain@/@username@)";
              };
            };
          }
        );
        default = null;
        description = ''
          Git identity to enforce as repo-local config. Repo-local config
          outranks all global config, so commits made in this repo use
          this identity regardless of who or what commits.
        '';
      };
    };
  };

  # @domain@/@username@ stay as placeholders here; reposync reads
  # domainFile/usernameFile and substitutes them at load time, so this file
  # is also what a by-hand `reposync sync` picks up from ~/.config.
  configJson = pkgs.writeText "reposync-config.json" (
    builtins.toJSON {
      inherit (cfg) repositories alertRepeatSeconds alertStateFile;
      inherit (cfg) discordWebhookFile domainFile usernameFile;
    }
  );

  syncScript = pkgs.writeShellScript "reposync-run" ''
    set -e

    export PATH="${
      lib.makeBinPath [
        pkgs.git
        pkgs.openssh
      ]
    }:$PATH"

    echo "Running reposync..."
    # Marks a timer run: reposync then waits out the first minutes after
    # boot. By-hand runs start at once.
    REPOSYNC_TIMER=1 ${config.flags.toolsBin}/reposync sync \
      --config-file "${configJson}" 2>&1 || echo "Warning: reposync failed with exit code $?"

    echo "Reposync completed"
  '';
in
{
  options.local.services.reposync = {
    enable = mkEnableOption "periodic git repository sync";

    interval = mkOption {
      type = types.int;
      default = 5 * 60;
      description = "Interval in seconds between sync runs (default: 5 minutes)";
    };

    alertRepeatSeconds = mkOption {
      type = types.int;
      default = 3 * 60 * 60;
      description = "Minimum seconds between repeated Discord alerts for the same failure";
    };

    alertStateFile = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Path to file for storing alert suppression state (defaults to platform-specific path)";
    };

    runAtLoad = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Whether to launch reposync immediately when the launchd job is loaded.
        Disable this to defer the first sync until the first StartInterval tick.
      '';
    };

    repositories = mkOption {
      type = types.listOf repoSubmodule;
      default = [ ];
      description = "Repositories to sync";
    };

    domainFile = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Path to file containing domain for @domain@ substitution in remote URLs";
    };

    usernameFile = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Path to file containing username for @username@ substitution in remote URLs";
    };

    discordWebhookFile = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Path to file containing Discord webhook URL for failure notifications";
    };
  };

  config = mkIf cfg.enable {
    assertions = concatMap (repo: [
      {
        assertion = repo.bundleFile == null || repo.remoteUrl == null;
        message = "local.services.reposync: ${repo.path} sets both bundleFile and remoteUrl; a repo has one remote.";
      }
      {
        # Cloning would put .git inside the work tree.
        assertion = repo.gitDir == null || repo.remoteUrl == null;
        message = "local.services.reposync: ${repo.path} sets gitDir with remoteUrl; gitDir repos are local-only or bundle-backed.";
      }
    ]) cfg.repositories;

    # Default config for running `reposync` by hand.
    xdg.configFile."reposync/config.json".source = configJson;

    local.launchd.services.reposync = mkIf pkgs.stdenv.hostPlatform.isDarwin {
      enable = true;
      keepAlive = false;
      inherit (cfg) runAtLoad;
      waitForSecrets =
        cfg.discordWebhookFile != null || cfg.domainFile != null || cfg.usernameFile != null;

      command = "${syncScript}";

      extraServiceConfig = {
        StartInterval = cfg.interval;
      };
    };

    # On NixOS, sops-nix is a system unit rendered in stage-2 boot (long before
    # any user unit starts), so secrets are already present and no user-level
    # dependency on it is needed or possible. We only order on the network.
    systemd.user.services.reposync = mkIf pkgs.stdenv.hostPlatform.isLinux {
      Unit = {
        Description = "Sync git repositories";
        After = [ "network-online.target" ];
        Wants = [ "network-online.target" ];
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${syncScript}";
      };
    };

    systemd.user.timers.reposync = mkIf pkgs.stdenv.hostPlatform.isLinux {
      Unit.Description = "Run reposync periodically";
      Timer = {
        OnBootSec = "1min";
        OnUnitActiveSec = "${toString cfg.interval}s";
        Persistent = true;
        Unit = "reposync.service";
      };
      Install.WantedBy = [ "timers.target" ];
    };
  };
}
