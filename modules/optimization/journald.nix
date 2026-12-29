{...}: {
  services.journald.settings.Journal = {
    Storage = "persistent";
    SystemMaxUse = "2G";
    SystemKeepFree = "1G";
    MaxRetentionSec = "1month";
  };
}
