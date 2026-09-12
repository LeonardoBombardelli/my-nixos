# agenix recipients. Edit a secret with:
#   doas agenix -e <name>.age -i /etc/ssh/ssh_host_ed25519_key
let
  haruspex = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH83apUlgpxa4JUBVbbhX3G9/oPzPwtFMPKdtYrmgTe6 root@haruspex";
in
{
  "restic-password.age".publicKeys = [ haruspex ];
  "restic-repository.age".publicKeys = [ haruspex ];
}
