{
  sops.secrets.discord-webhook-notifications = {
    key = "discord/webhooks/notifications";
  };

  local.services.notifications.digest = {
    enable = true;
    at = "21:00";
  };
}
