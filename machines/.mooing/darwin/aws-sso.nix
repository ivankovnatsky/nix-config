{ config, ... }:
{
  # aws-sso-cli config (~/.aws-sso/config.yaml), linked by home/aws-sso.nix.
  # https://synfinatic.github.io/aws-sso-cli/latest/config/
  sops.secrets."aws/ssoId" = { };
  sops.secrets."aws/region" = { };
  sops.secrets."aws/profile1" = { };
  sops.secrets."aws/profile2" = { };
  sops.secrets."aws/account1" = { };
  sops.secrets."aws/account2" = { };
  sops.secrets."aws/role" = { };

  sops.templates."aws-sso-config.yaml" = {
    owner = config.system.primaryUser;
    content = ''
      SSOConfig:
        Default:
          SSORegion: ${config.sops.placeholder."aws/region"}
          StartUrl: https://${config.sops.placeholder."aws/ssoId"}.awsapps.com/start
          Accounts:
            ${config.sops.placeholder."aws/account1"}:
              Roles:
                ${config.sops.placeholder."aws/role"}:
                  Profile: ${config.sops.placeholder."aws/profile1"}
            ${config.sops.placeholder."aws/account2"}:
              Roles:
                ${config.sops.placeholder."aws/role"}:
                  Profile: ${config.sops.placeholder."aws/profile2"}
      DefaultSSO: Default
      DefaultRegion: ${config.sops.placeholder."aws/region"}
      # Console session minutes; aws-sso caps at 720 (12h). Permission set may cap lower.
      ConsoleDuration: 720
    '';
  };
}
