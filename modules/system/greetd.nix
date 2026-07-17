{ pkgs, ... }:
{
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --asterisks";
        user = "greeter";
      };
    };
  };

  services.fprintd.enable = true;

  security.pam.services = {
    greetd = {
      fprintAuth = true;

      rules = {
        auth.fprintd.order = 200;
      };

      text = ''
        auth       requisite    pam_nologin.so
        auth       sufficient   pam_unix.so try_first_pass likeauth
        auth       sufficient   ${pkgs.fprintd}/lib/security/pam_fprintd.so
        auth       include      login
        account    include      login
        password   include      login
        session    include      login
      '';
    };

    swaylock.text = ''
      auth       sufficient   pam_unix.so try_first_pass likeauth
      auth       sufficient   ${pkgs.fprintd}/lib/security/pam_fprintd.so
      account    include      login
      password   include      login
      session    include      login
    '';
  };

}
