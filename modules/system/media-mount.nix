{ ... }:
{
  services.gvfs.enable = true;       # USB automount, MTP, trash
  services.udisks2.enable = true;    # disk management daemon

  programs.fuse.enable = true;
  programs.fuse.userAllowOther = true;
  boot.supportedFilesystems = [ "fuse" ];
}