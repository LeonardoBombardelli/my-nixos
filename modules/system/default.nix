{ ... }:
{
  imports = [
    ./nix.nix
    ./niri.nix
    ./networking.nix
    ./audio.nix
    ./media-mount.nix
    ./xdg-portals.nix
    ./greetd.nix
    ./fonts.nix
    ./stylix.nix
    ./users.nix
    ./nvidia.nix
    ./steam.nix
    ./appimage.nix
    ./podman.nix
    ./tailscale.nix
    ./sunshine.nix
    ./sysctl-hardening.nix
    ./coredump.nix
    ./auditd.nix
    ./doas.nix
    ./apparmor.nix
    ./secrets.nix
    ./backups
  ];
}
