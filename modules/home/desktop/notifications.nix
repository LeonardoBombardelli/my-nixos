{ ... }:
{
  services.mako = {
    enable = true;
    settings = {
      default-timeout = 3000;
      ignore-timeout = false;
      history = true;
      max-history = 4;
      sort = "-time";
    };
  };

  programs.niri.settings = {
    spawn-at-startup = [
      { argv = [ "mako" ]; }
    ];
  };
}
