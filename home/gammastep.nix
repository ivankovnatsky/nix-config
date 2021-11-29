{
  services = {
    gammastep = {
      enable = true;

      latitude = "0.0,";
      longitude = "0.0";

      settings = {
        # otherwise causes funky color tilt
        general = { fade = 0; };
      };

      temperature = {
        day = 5500;
        night = 3700;
      };
    };
  };
}
