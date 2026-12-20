{
  config,
  lib,
  ...
}:

let
  cfg = config.pear.system.laptop;
in
{
  options.pear.system.laptop.enable = lib.mkEnableOption "laptop support";

  config = lib.mkIf cfg.enable {
    services.watt.enable = true;

    boot.extraModprobeConfig = ''
      # Enable the iGPU by default if present
      options apple-gmux force_igd=y
    '';

    boot.kernelParams = [
      "i915.enable_guc=3"
    ];
  };
}
