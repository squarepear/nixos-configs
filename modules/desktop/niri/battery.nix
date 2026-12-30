{
  config,
  lib,
  pearlib,
  pkgs,
  ...
}:

let
  cfg = config.pear.desktop.niri;
  laptopCfg = config.pear.system.laptop;

  wpBat = pkgs.writeShellScriptBin "wp-bat" ''
    set -e

    battery=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n1 || true)
    if [ -z "$battery" ]; then
      exit 0
    fi

    capacity=$(cat "$battery/capacity")
    status=$(cat "$battery/status")

    case "$status" in
      Charging) text="Charging" ;;
      Full) text="Charged" ;;
      Discharging) text="Battery" ;;
      *) text="Battery ($status)" ;;
    esac

    notify-send -t 4000 -a 'wp-bat' \
      -h string:x-canonical-private-synchronous:battery \
      -h "int:value:$capacity" \
      "$text $capacity%"
  '';
in
{
  config = lib.mkIf (cfg.enable && laptopCfg.enable) {
    home-manager.users = pearlib.perUser (_: {
      home.packages = [
        wpBat
      ];

      services.batsignal = {
        enable = true;
        extraArgs = [
          "-w"
          "20"
          "-c"
          "10"
          "-d"
          "5"
          "-f"
          "100"
          "-p"
          "-e"
          "-m"
          "10"
          "-W"
          "Battery low"
          "-C"
          "Battery critically low"
          "-D"
          "${wpBat}/bin/wp-bat"
          "-F"
          "Charged"
          "-P"
          "Charging"
          "-U"
          "Battery"
        ];
      };
    });
  };
}
