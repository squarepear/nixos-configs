{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.pear.services.tuigreet;
  colors = import ../desktop/niri/colors.nix;
  tomlFormat = pkgs.formats.toml { };

  pokedex = (import ../../hosts/info.nix).${config.networking.hostName}.pokedex or null;

  tuigreetArgs = "--cmd ${lib.escapeShellArg cfg.sessionCommand}";

  defaultSettings = {
    display = {
      show_time = true;
      time_format = "%a %b %d %Y %r";
      battery = config.pear.system.laptop.enable;
    };
    remember = {
      username = true;
    }
    // lib.optionalAttrs config.pear.users.enable {
      default_user = config.pear.users.primaryUser;
    };
    layout.width = 90;
    theme = {
      border = "#${colors.base0D}";
      container = "#${colors.base01}";
      text = "#${colors.base05}";
      time = "#${colors.base0C}";
      title = "#${colors.base06}";
      greet = "#${colors.base0E}";
      prompt = "#${colors.base0D}";
      input = "#${colors.base07}";
      action = "#${colors.base0B}";
      button = "#${colors.base09}";
    };
    background = {
      kind = "doom";
      fps = 60;
      doom = {
        height = 7;
        spread = 2;
        top_color = "#${colors.base08}";
        middle_color = "#${colors.base09}";
        bottom_color = "#${colors.base0A}";
      };
    };
  };

  sessionCommand =
    if pokedex == null then
      "${lib.getExe pkgs.tuigreet} ${tuigreetArgs}"
    else
      pkgs.writeShellScript "tuigreet-session" ''
        export SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
        fallback="#${toString pokedex} - ${config.networking.hostName}"
        entry=$(${lib.getExe' pkgs.coreutils "timeout"} 5 ${lib.getExe pkgs.pokedex} ${toString pokedex} 2>/dev/null || true)
        [[ -n "$entry" ]] || entry="$fallback"
        exec ${lib.getExe pkgs.tuigreet} --greeting "$entry" ${tuigreetArgs}
      '';
in
{
  options.pear.services.tuigreet = {
    enable = lib.mkEnableOption "tuigreet as the greetd greeter";

    sessionCommand = lib.mkOption {
      type = lib.types.str;
      description = "Session command passed to tuigreet via --cmd.";
    };

    settings = lib.mkOption {
      type = lib.types.submodule { freeformType = tomlFormat.type; };
      default = { };
      description = "tuigreet configuration (merged over the themed defaults), serialized as TOML to /etc/tuigreet/config.toml.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.greetd = {
      enable = true;
      useTextGreeter = true;
      settings.default_session.command = "${sessionCommand}";
    };

    environment.etc."tuigreet/config.toml".source = tomlFormat.generate "tuigreet-config.toml" (
      lib.recursiveUpdate defaultSettings cfg.settings
    );

    pear.system.impermanence.persist.directories = lib.mkIf config.pear.system.impermanence.enable [
      {
        directory = "/var/cache/tuigreet";
        user = "greeter";
        group = "greeter";
        mode = "0755";
      }
    ];
  };
}
