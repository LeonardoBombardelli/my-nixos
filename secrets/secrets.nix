# agenix recipients. Edit a secret with:
#   doas agenix -e <name>.age -i /etc/ssh/ssh_host_ed25519_key
let
  haruspex = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH83apUlgpxa4JUBVbbhX3G9/oPzPwtFMPKdtYrmgTe6 root@haruspex";
  thaumaturge = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIChci3SH44cjY8eblIwnqbG0wFz7HULmWiOpI/SWcSZ2 root@thaumaturge";
  hosts = [
    haruspex
    thaumaturge
  ];
in
{
  "restic-password.age".publicKeys = hosts;
  "restic-repository.age".publicKeys = hosts;
}
