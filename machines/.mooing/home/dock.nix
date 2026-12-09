{
  config,
  ...
}:

let
  homePath = config.home.homeDirectory;

in
{
  local = {
    dock.enable = true;
    dock.username = config.home.username;
    dock.entries = [
      { path = "/System/Applications/Apps.app/"; }
      { path = "/Applications/Safari.app/"; }
      { path = "/System/Applications/Messages.app/"; }
      { path = "/System/Applications/Mail.app/"; }
      { path = "/System/Applications/Calendar.app/"; }
      { path = "/System/Applications/Contacts.app/"; }
      { path = "/System/Applications/iPhone Mirroring.app/"; }
      { path = "/System/Applications/App Store.app/"; }
      { path = "/System/Applications/System Settings.app/"; }

      {
        type = "spacer";
        section = "apps";
      }

      { path = "/System/Applications/Utilities/Terminal.app/"; }
      { path = "/System/Applications/Utilities/Activity Monitor.app/"; }
      { path = "/System/Applications/Passwords.app/"; }

      {
        type = "spacer";
        section = "apps";
      }

      # Brew casks
      { path = "/Applications/kitty.app/"; }
      { path = "/Applications/Firefox Developer Edition.app/"; }
      { path = "/Applications/Google Chrome.app/"; }
      { path = "/Applications/Bitwarden.app/"; }
      { path = "/Applications/ChatGPT.app/"; }
      { path = "/Applications/Claude.app/"; }
      { path = "/Applications/Obsidian.app/"; }
      { path = "/Applications/TaskForge.app/"; }
      { path = "/Applications/WhatsApp.app/"; }
      { path = "/Applications/Signal.app/"; }
      { path = "/Applications/Microsoft Teams.app/"; }
      { path = "/Applications/Microsoft Outlook.app/"; }
      { path = "/Applications/Microsoft Excel.app/"; }
      { path = "/Applications/Microsoft Word.app/"; }

      {
        path = "${homePath}/Downloads/";
        section = "others";
      }
      {
        path = "${homePath}/Screenshots/";
        section = "others";
      }
    ];
  };
}
