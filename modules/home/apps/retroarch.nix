{ lib, osConfig, ... }:
{
  programs.retroarch = {
    enable = true;
    cores = {
      mesen.enable = true;
      snes9x.enable = true;
      mgba.enable = true;
      mupen64plus.enable = true;
      melonds.enable = true;
      swanstation.enable = true;
      ppsspp.enable = true;
      pcsx2.enable = true;
    };
  };

  xdg.desktopEntries.retroarch-nvidia =
    lib.mkIf osConfig.hardware.nvidia.prime.offload.enableOffloadCmd
      {
        name = "RetroArch (NVIDIA)";
        genericName = "Game emulator frontend";
        exec = "nvidia-offload retroarch %F";
        icon = "com.libretro.RetroArch";
        categories = [
          "Game"
          "Emulator"
        ];
        terminal = false;
      };
}
