{ config, ... }:

{
  services = {
    ${config.variables.nightShiftManager} = {
      enable = true;

      latitude = "0.0";
      longitude = "0.0";

      temperature = {
        day = 5500;
        night = 3700;
      };
    };
  };
}
