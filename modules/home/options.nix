{ lib, ... }:
{
  options.my = {
    laptop = lib.mkEnableOption "notebook-only user settings (brightness keys, battery module and notifications)";

    idle = {
      lockAfter = lib.mkOption {
        type = lib.types.ints.positive;
        default = 300;
        description = "Seconds of inactivity before the screen locks.";
      };
      screenOffAfter = lib.mkOption {
        type = lib.types.ints.positive;
        default = 360;
        description = "Seconds of inactivity before the monitors turn off.";
      };
      suspendAfter = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1800;
        description = "Seconds of inactivity before the system suspends.";
      };
    };
  };
}
