{
  # Wi-Fi > Ask to join hotspots: Automatic. No nix-darwin option for this;
  # airportd reads AutoHotspotMode from its system preferences.
  system.defaults.CustomSystemPreferences."/Library/Preferences/SystemConfiguration/com.apple.airport.preferences" =
    {
      AutoHotspotMode = "Automatic";
    };
}
