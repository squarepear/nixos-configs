{
  lib,
  pearlib,
  pkgs,
  ...
}:

{
  home-manager.users = pearlib.perUser (_: {
    services.hypridle.settings.general.after_sleep_cmd = lib.mkForce (
      "niri msg action power-off-monitors; ${lib.getExe' pkgs.coreutils "sleep"} 1; niri msg action power-on-monitors"
    );
  });

  pear = {
    system.bootvine.enable = true;
    system.secureboot.enable = true;
    system.impermanence.enable = true;

    system.vendor.cpu = "intel";
    system.vendor.gpu = "amd";
    system.laptop.enable = true;
    system.audio.enableEasyEffects = false;

    desktop = {
      environment = "niri";

      displays = [
        {
          output = "eDP-1";
          width = 3072;
          height = 1920;
          refreshRate = 60.0;
          scale = 1.0;
          x = 0;
          y = 0;
          primary = true;
        }
      ];
    };

    system.profiles = [
      "desktop"
      "gaming"
      "development"
    ];
  };
}
