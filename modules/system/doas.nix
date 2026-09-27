{ ... }:
{
  security.sudo.enable = false;

  security.doas = {
    enable = true;

    extraRules = [
      {
        users = [ "lbbombardelli" ];
        persist = true;
      }
    ];
  };
}
