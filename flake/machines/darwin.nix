{ makeStableBaseDarwinSystem, makeFullDarwinConfig }:
{
  "Ivans-MacBook-Pro" = makeFullDarwinConfig {
    hostname = "Ivans-MacBook-Pro";
    system = "aarch64-darwin";
    username = "ivan";
    modules = [
      {
        networking.hostName = "Ivans-MacBook-Pro";
        users.users.ivan.home = "/Users/ivan";
        system.stateVersion = 4;
      }
    ];
    homeModules = [
      (
        { username, ... }:
        {
          home.username = "${username}";
          home.stateVersion = "23.11";
        }
      )
    ];
  };

  "Ivans-MacBook-Air" = makeFullDarwinConfig {
    hostname = "Ivans-MacBook-Air";
    system = "aarch64-darwin";
    username = "ivan";
    modules = [
      (
        { username, ... }:
        {
          networking.hostName = "Ivans-MacBook-Air";
          users.users.${username}.home = "/Users/${username}";
          system.stateVersion = 4;
        }
      )
    ];
    homeModules = [
      (
        { username, ... }:
        {
          home.username = "${username}";
          home.stateVersion = "22.05";
        }
      )
    ];
  };

  "Ivans-Mac-mini" = makeStableBaseDarwinSystem {
    hostname = "Ivans-Mac-mini";
    system = "aarch64-darwin";
    username = "ivan";
    modules = [
      (
        { username, ... }:
        {
          networking.hostName = "Ivans-Mac-mini";
          users.users.${username}.home = "/Users/${username}";
          system.stateVersion = 5;
        }
      )
    ];
  };

  "Work-Macbook-Name-Lastname" = makeFullDarwinConfig {
    hostname = "Work-Macbook-Name-Lastname";
    system = "aarch64-darwin";
    username = "Ivan.Kovnatskyi";
    modules = [
      (
        { username, ... }:
        {
          # Kandji sets it automatically, kept for reference.
          # networking.hostName = "Work-Macbook-Name-Lastname";
          users.users.${username}.home = "/Users/${username}";
          system.stateVersion = 4;
        }
      )
    ];
    homeModules = [
      (
        { username, ... }:
        {
          home.username = "${username}";
          home.stateVersion = "24.05";
        }
      )
    ];
  };
}
