{ config, lib, ... }:
let
  cfg = config.services.tailscale;
in
{
  services.tailscale = {
    enable = false;
    openFirewall = true;
  };

  networking.firewall.trustedInterfaces = lib.mkIf cfg.enable [ cfg.interfaceName ];
}
