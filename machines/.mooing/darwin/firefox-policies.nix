{
  # Firefox Developer Edition reads enterprise policies from its bundle ID
  # domain. Let Teams web open msteams: links without the "Allow" prompt.
  system.defaults.CustomSystemPreferences."/Library/Preferences/org.mozilla.firefoxdeveloperedition" =
    {
      EnterprisePoliciesEnabled = true;
      AutoLaunchProtocolsFromOrigins = [
        {
          protocol = "msteams";
          allowed_origins = [
            "https://teams.microsoft.com"
            "https://teams.cloud.microsoft"
          ];
        }
      ];
    };
}
