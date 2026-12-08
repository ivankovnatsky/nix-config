{
  # Unmanaged Macs may ignore some policies (force-install too); check chrome://policy.
  system.defaults.CustomUserPreferences."com.google.Chrome" = {
    "BrowserSignin" = 0;
    "DefaultNotificationsSetting" = 2;
    # Claude (Anthropic).
    "ExtensionInstallForcelist" = [
      "fcoeoabgfenejglbffodgkkbkcdhcgfn;https://clients2.google.com/service/update2/crx"
    ];
    "HardwareAccelerationModeEnabled" = true;
    "PasswordManagerEnabled" = false;
    "RestoreOnStartup" = 1;
    "SearchSuggestEnabled" = false;
    "SpellcheckEnabled" = true;
    "SpellcheckLanguage" = [ "en-US" ];
    "SyncDisabled" = true;
    "TranslateEnabled" = true;
  };
}
