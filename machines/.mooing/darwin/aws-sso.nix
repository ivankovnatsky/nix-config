{ config, ... }:
{
  # aws-sso-cli config (~/.aws-sso/config.yaml), linked by home/aws-sso.nix.
  # https://synfinatic.github.io/aws-sso-cli/latest/config/
  sops.secrets."aws/ssoId" = { };
  sops.secrets."aws/region" = { };

  sops.templates."aws-sso-config.yaml" = {
    owner = config.system.primaryUser;
    content = ''
      SSOConfig:
        Default:
          SSORegion: ${config.sops.placeholder."aws/region"}
          StartUrl: https://${config.sops.placeholder."aws/ssoId"}.awsapps.com/start
      DefaultSSO: Default
      DefaultRegion: ${config.sops.placeholder."aws/region"}
      # Console session minutes; aws-sso caps at 720 (12h). Permission set may cap lower.
      ConsoleDuration: 720
    '';
  };
}
