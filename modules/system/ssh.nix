{
  config,
  lib,
  inputs,
  ...
}:
let
  keysFile = "${inputs.private}/ssh-authorized-keys.json";
  keys = lib.optionalAttrs (builtins.pathExists keysFile) (
    builtins.fromJSON (builtins.readFile keysFile)
  );
in
{
  services.openssh = {
    enable = true;
    # Reachable only through the trusted tailscale0 interface (see tailscale.nix).
    openFirewall = false;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = [ config.my.user ];
    };
  };

  users.users.${config.my.user}.openssh.authorizedKeys.keys = builtins.attrValues keys;
}
