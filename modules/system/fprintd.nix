{ config, ... }:
{
  services.fprintd.enable = true;

  security.pam.services = {
    login.fprintAuth = false;

    swaylock = {
      fprintAuth = true;
      rules.auth.fprintd.order = config.security.pam.services.swaylock.rules.auth.unix.order + 10;
    };
  };
}
