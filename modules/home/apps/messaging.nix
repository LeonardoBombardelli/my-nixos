{ pkgs, ... }:
{
  home.packages = with pkgs; [
    signal-desktop
  ];

  programs.nixcord = {
    enable = true;

    discord.silenceNoModClientWarning = true;
    legcord.enable = true;

    config = {
      useQuickCss = true;
      frameless = true;
    };
  };
}
