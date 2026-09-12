{ config, ... }:
let
  # Password first (also unlocks the keyring); an empty password falls through to the fingerprint reader.
  passwordThenFingerprint = service: {
    fprintAuth = true;
    rules.auth.fprintd.order = config.security.pam.services.${service}.rules.auth.unix.order + 10;
  };
in
{
  services.fprintd.enable = true;

  security.pam.services = {
    # greetd's PAM stack is a substack of `login`, so this also covers TTY logins.
    login = passwordThenFingerprint "login";
    swaylock = passwordThenFingerprint "swaylock";
  };
}
