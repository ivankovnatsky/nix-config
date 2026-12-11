{ ... }:

let
  # Claude (Anthropic), Bitwarden.
  extensionIds = [
    "fcoeoabgfenejglbffodgkkbkcdhcgfn"
    "nngceckbapebfimnlniiiahkandclblb"
  ];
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
    "TranslateEnabled" = false;
  };
}
