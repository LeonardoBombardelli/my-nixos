{ lib, ... }:
{
  options.my.user = lib.mkOption {
    type = lib.types.str;
    description = "Name of the main (desktop) user account.";
  };
}
