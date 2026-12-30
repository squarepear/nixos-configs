{
  config,
  inputs,
  lib,
  pearlib,
  pkgs,
  ...
}:

let
  cfg = config.pear.desktop.niri;

  system = pkgs.stdenv.hostPlatform.system;

  niriSession = pkgs.writeShellScript "niri-session" ''
    export XDG_SESSION_TYPE=wayland
    exec ${config.programs.niri.package}/bin/niri-session
  '';
in
{
  imports = [
    ./battery.nix
    ./hm-base.nix
    ./lock.nix
    ./mako.nix
    ./settings.nix
    ./tofi.nix
  ];

  options.pear.desktop.niri = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.pear.desktop.environment == "niri";
    };

    unstable = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = lib.mkIf cfg.enable {
    nixpkgs.overlays = [ inputs.niri.overlays.niri ];

    programs.niri = {
      enable = true;
      package =
        if cfg.unstable then
          inputs.niri.packages.${system}.niri-unstable
        else
          inputs.niri.packages.${system}.niri-stable;
    };

    programs.xwayland.enable = true;

    pear.programs = {
      vscode.enable = true;
      kitty.enable = true;
    };

    services.greetd = {
      enable = true;
      useTextGreeter = true;
      settings = {
        initial_session = {
          command = niriSession;
          user = config.users.users.${config.pear.users.primaryUser}.name;
        };
        default_session.command = "${config.services.greetd.package}/bin/agreety --cmd ${niriSession}";
      };
    };

    systemd.user.services.niri.enableDefaultPath = false;

    home-manager.users = pearlib.perUser (_: {
      imports = [ inputs.niri.homeModules.niri ];

      programs.niri = {
        enable = true;
        package =
          if cfg.unstable then
            inputs.niri.packages.${system}.niri-unstable
          else
            inputs.niri.packages.${system}.niri-stable;

        settings = {

        };
      };
    });
  };
}
