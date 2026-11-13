{ pkgs, ... }:
{
  home.packages = with pkgs; [
    (python313.withPackages (
      ps: with ps; [
        grip
        # markitdown — pulls python3-speechrecognition → openai-whisper, whose
        # check phase fails on aarch64-darwin ("Failed to load audio" via
        # ffmpeg in the sandbox). Re-enable once upstream nixpkgs lands a fix.
        # markitdown
        (jira.overridePythonAttrs (old: {
          propagatedBuildInputs = (old.propagatedBuildInputs or [ ]) ++ old.optional-dependencies.cli;
        }))
      ]
    ))
    launchd-mgmt
    nextdns-app
    holos-uk

    # AWS
    aws-console
    aws-profile
    aws-sso-creds
    eks-node-viewer

    # Kubernetes
    (wrapHelm kubernetes-helm { plugins = with pkgs.kubernetes-helmPlugins; [ helm-secrets ]; })
    k8s-context
    kail
    kubectl-images
    kubectl-view-secret
    kubepug

    # Jira and Confluence
    confluence
    jcli
    jira-custom

    # Misc
    coreutils
    defaultbrowser
    dockutil
    git-worktree-init
    kitty-copy
    pblock
  ];

  # Copy (not symlink) Nix apps so Spotlight and Apps can find them.
  targets.darwin.linkApps.enable = false;
  targets.darwin.copyApps.enable = true;
}
