{ ... }:
{
  imports = [
    ./nix.nix
    ./niri.nix
    ./bluetooth.nix
    ./networking.nix
    ./audio.nix
    ./media-mount.nix
    ./power.nix
    ./xdg-portals.nix
    ./greetd.nix
    ./fonts.nix
    ./stylix.nix
    ./users.nix
    ./nvidia_notebook.nix
    ./steam.nix
    ./podman.nix
    ./tailscale.nix
    ./sysctl-hardening.nix
    ./coredump.nix
    ./auditd.nix
    ./doas.nix
    ./apparmor.nix
    ./backups
  ];
}
