{ ... }:
{
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
    settings = {
      General.DiscoverableTimeout = 0;
      General.PairableTimeout = 0;
      Policy.AutoEnable = false;
    };
  };

  services.blueman.enable = true;
}
