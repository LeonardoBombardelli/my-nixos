{ ... }:
{
  systemd.coredump.enable = false;

  boot.kernel.sysctl."kernel.core_pattern" = "|/bin/false";

  security.pam.loginLimits = [
    {
      domain = "*";
      type = "soft";
      item = "core";
      value = "0";
    }
    {
      domain = "*";
      type = "hard";
      item = "core";
      value = "0";
    }
  ];
}
