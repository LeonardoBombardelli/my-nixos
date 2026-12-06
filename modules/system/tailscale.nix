{ config, lib, ... }:
let
  cfg = config.services.tailscale;
in
{
  services.tailscale = {
    enable = true;
    openFirewall = true;
    extraSetFlags = [ "--accept-dns=false" ];
  };

  networking.firewall.trustedInterfaces = lib.mkIf cfg.enable [ cfg.interfaceName ];
}
