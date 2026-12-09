{ config, pkgs, ... }:

let
  # Claude (Anthropic), Bitwarden.
  extensionIds = [
    "fcoeoabgfenejglbffodgkkbkcdhcgfn"
    "nngceckbapebfimnlniiiahkandclblb"
  ];
  externalExtension =
    id:
    (pkgs.formats.json { }).generate "${id}.json" {
      external_update_url = "https://clients2.google.com/service/update2/crx";
    };
in
{
  # User-domain prefs are recommended-level policy; without MDM Chrome drops sensitive ones; check chrome://policy.
  system.defaults.CustomUserPreferences."com.google.Chrome" = {
    "BrowserSignin" = 0;
    "DefaultBrowserSettingEnabled" = false;
    "DefaultNotificationsSetting" = 2;
    "ExtensionInstallForcelist" = map (
      id: "${id};https://clients2.google.com/service/update2/crx"
    ) extensionIds;
    "HardwareAccelerationModeEnabled" = true;
    "HighEfficiencyModeEnabled" = true;
    "MetricsReportingEnabled" = false;
    "PasswordManagerEnabled" = false;
    "PromotionsEnabled" = false;
    "RestoreOnStartup" = 1;
    "SearchSuggestEnabled" = false;
    "SpellcheckEnabled" = true;
    "SpellcheckLanguage" = [ "en-US" ];
    "SyncDisabled" = true;
    "TranslateEnabled" = true;
  };

  home-manager.users.${config.system.primaryUser} =
    { config, ... }:
    let
      chromeDir = "${config.home.homeDirectory}/Library/Application Support/Google/Chrome";
    in
    {
      local.tools.settings.files = [
        # Sentinel skips the first-run dialog (default browser, usage stats); policies can't without MDM.
        {
          source = "${pkgs.writeText "chrome-first-run" ""}";
          target = "${chromeDir}/First Run";
          mode = "0644";
          once = true;
        }
      ]
      # Forcelist is ignored without MDM; external extensions install after one prompt in Chrome.
      ++ map (id: {
        source = "${externalExtension id}";
        target = "${chromeDir}/External Extensions/${id}.json";
        mode = "0644";
      }) extensionIds;
    };
}
