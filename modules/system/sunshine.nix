{ ... }:
{
  services.sunshine = {
    enable = true;
    # KMS capture needs CAP_SYS_ADMIN; Sunshine runs as a setcap wrapper instead of root.
    capSysAdmin = true;
    openFirewall = true;
    # On demand only: `sunshine-start`; pair the TV once at https://localhost:47990.
    autoStart = false;
  };

  environment.shellAliases = {
    sunshine-start = "systemctl --user start sunshine && echo 'Sunshine web UI: https://localhost:47990'";
    sunshine-stop = "systemctl --user stop sunshine";
  };
}
