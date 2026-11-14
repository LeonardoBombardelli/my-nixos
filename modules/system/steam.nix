{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = false; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = false; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = false; # Open ports in the firewall for Steam Local Network Game Transfers
  };

  environment.systemPackages = lib.mkIf config.hardware.nvidia.prime.offload.enableOffloadCmd [
    (pkgs.makeDesktopItem {
      name = "steam-nvidia";
      desktopName = "Steam (NVIDIA)";
      genericName = "Game library";
      exec = "nvidia-offload steam %U";
      icon = "steam";
      categories = [ "Game" ];
    })
  ];

  programs.gamemode.enable = true;
}
