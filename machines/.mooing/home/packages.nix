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
    typos
    launchd-mgmt
    nextdns-app

    # AWS
    aws-console
    aws-profile
    aws-sso-cli
    aws-sso-creds
    awscli2
    aws-cdk-cli
    eks-node-viewer
    ssm-session-manager-plugin

    # Kubernetes
    (wrapHelm kubernetes-helm { plugins = with pkgs.kubernetes-helmPlugins; [ helm-secrets ]; })
    k8s-context
    k9s
    kail
    krew
    kubecolor
    kubectl
    kubectl-images
    kubectl-view-secret
    kubectx
    kubepug
    kustomize

    # Jira and Confluence
    confluence
    jcli
    jira-cli-go
    jira-custom

    # Misc
    bun
    coreutils
    curlie
    defaultbrowser
    dockutil
    doggo
    git-worktree-init
    hadolint
    kitty-copy
    ldns
    mise
    pblock
    pulumi
    vals
    yazi
    yq
  ];

  # Copy (not symlink) Nix apps so Spotlight and Apps can find them.
  targets.darwin.linkApps.enable = false;
  targets.darwin.copyApps.enable = true;
}
