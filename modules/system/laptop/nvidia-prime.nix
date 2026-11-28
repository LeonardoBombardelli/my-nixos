{ lib, ... }:
{
  # Intel iGPU drives the displays; the NVIDIA GPU is used on demand via `nvidia-offload`.
  services.xserver.videoDrivers = lib.mkBefore [ "modesetting" ];

  hardware.nvidia = {
    powerManagement.finegrained = true;

    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };

      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };
}
