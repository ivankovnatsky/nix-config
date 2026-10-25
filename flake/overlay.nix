{ inputs }:
final: prev:
let
  # 1. Automatic overlays from overlays/ directory
  overlayDirs = builtins.readDir ../overlays;
  overlayList = builtins.mapAttrs (name: type: { inherit name type; }) overlayDirs;

  # Special arguments for specific overlays (like nixpkgs all-packages.nix)
  overlayArgs = {
    gwq = {
      inherit (masterOverlays.nixpkgs-nixos-master) go_1_26;
    };
    open-webui = {
      inherit (prev) open-webui;
    };
  };

  autoOverlays = builtins.foldl' (
    acc: dir:
    acc
    // {
      ${dir.name} = prev.callPackage (../overlays + "/${dir.name}") (overlayArgs.${dir.name} or { });
    }
  ) { } (builtins.filter (dir: dir.type == "directory") (builtins.attrValues overlayList));

  # 2. Automatic packages from packages/ directory
  packageDirs = builtins.readDir ../packages;
  packageList = builtins.mapAttrs (name: type: { inherit name type; }) packageDirs;

  # Special arguments for specific packages (to break overlay self-reference cycles)
  packageArgs = {
  };

  autoPackages =
    builtins.foldl'
      (
        acc: dir:
        acc
        // {
          ${dir.name} = prev.callPackage (../packages + "/${dir.name}") (packageArgs.${dir.name} or { });
        }
      )
      { }
      (
        builtins.filter (
          dir: dir.type == "directory" && builtins.pathExists (../packages + "/${dir.name}/default.nix")
        ) (builtins.attrValues packageList)
      );

  # 3. Nixpkgs-master and unstable packages
  inherit (final.stdenv.hostPlatform) system;
  # Older nixpkgs inputs reject nulls for options that now default to functions.
  safeConfig = final.lib.filterAttrs (_: value: value != null) final.config;
  masterOverlays = {
    nixpkgs-nixos-master = import inputs.nixpkgs-nixos-master {
      inherit system;
      config = safeConfig;
    };
  };

  # 4. Direct packages from other flakes
  flakeOverlays = {
    inherit (inputs.username.packages.${system}) username;
    inherit (inputs.podservice.packages.${system}) podservice;
  };

  # 5. In-place overrides of upstream nixpkgs derivations
  extraOverrides = {
    # Pure-Go internal link with -buildid= leaves no LC_UUID; macOS Local
    # Network privacy then can't match the binary and silently blocks LAN
    # connections (beszel-hub → a3 agent). -B sets a fixed UUID. The GPU
    # capability tests depend on the build host's GPU tools and fail on mini.
    beszel =
      if prev.stdenv.hostPlatform.isDarwin then
        prev.beszel.overrideAttrs (o: {
          doCheck = false;
          ldflags = o.ldflags ++ [
            "-B"
            "0x${builtins.hashString "md5" "${o.pname}-${o.version}"}"
          ];
        })
      else
        prev.beszel;

    # kvazaar tests get killed by the macOS sandbox/OOM during ffmpeg pipe
    # tests on aarch64-darwin, breaking ffmpeg-full → pydub → markitdown.
    kvazaar = prev.kvazaar.overrideAttrs (_: {
      doCheck = false;
    });

    # posthog is marked broken with mcp >= 2, breaking open-webui on a3; drop
    # once NixOS/nixpkgs#578265 lands.
    pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
      (_pyfinal: pyprev: {
        posthog = pyprev.posthog.overridePythonAttrs (old: {
          disabledTests = (old.disabledTests or [ ]) ++ [
            "test_prepare_tool_result_delivers_into_call_tool_result_models"
            "test_langchain_privacy_mode_sends_no_content_or_exception_event"
            "test_capture_from_worker_thread_wakes_loop_bound_queue"
          ];
          meta = old.meta // {
            broken = false;
          };
        });
      })
    ];

    # jeepney 0.9 in nixpkgs has issues breaking pass-import → pass and
    # secretstorage chains on darwin:
    #   1. installCheckPhase calls dbus-run-session, which cannot start on
    #      darwin (DBUS_LAUNCHD_SESSION_BUS_SOCKET unset). Tracked upstream:
    #      NixOS/nixpkgs#493775.
    #   2. pythonImportsCheck imports jeepney.io.trio, which imports `outcome`
    #      and `trio` at module top-level, neither propagated. We don't use
    #      the trio backend, so drop it from pythonImportsCheck instead of
    #      propagating its deps into every jeepney consumer's closure.
    python313 = prev.python313.override {
      packageOverrides = _pyfinal: pyprev: {
        jeepney = pyprev.jeepney.overrideAttrs (old: {
          doInstallCheck = false;
          pythonImportsCheck = builtins.filter (m: m != "jeepney.io.trio") (old.pythonImportsCheck or [ ]);
        });
      };
    };
  };

in
autoOverlays // autoPackages // masterOverlays // flakeOverlays // extraOverrides
