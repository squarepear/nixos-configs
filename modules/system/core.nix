{
  config,
  inputs,
  lib,
  pearlib,
  pkgs,
  ...
}:

let
  cfg = config.pear.system.core;
in
{
  options.pear.system.core = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = pearlib.profileEnabled "minimal";
      description = "Baseline system defaults shared by all hosts.";
    };

    timeZone = lib.mkOption {
      type = lib.types.str;
      default = "America/Indiana/Indianapolis";
    };

    locale = lib.mkOption {
      type = lib.types.str;
      default = "en_US.UTF-8";
    };

    flakePath = lib.mkOption {
      type = lib.types.str;
      default = "github:squarepear/nixos-configs";
    };
  };

  config = lib.mkIf cfg.enable {
    # Use latest nix version from nixpkgs
    nix.package = pkgs.nixVersions.latest;

    # Make flake inputs available in the Nix registry for nix command
    nix.registry = {
      nixpkgs.flake = inputs.nixpkgs;
    };

    # Set timezone
    time.timeZone = cfg.timeZone;

    # Locale + console.
    i18n.defaultLocale = cfg.locale;
    console = {
      font = "Lat2-Terminus16";
      keyMap = "us";
    };

    # Remove duplicate files in nix store.
    nix.settings.auto-optimise-store = true;

    # Add default fonts.
    fonts.enableDefaultPackages = true;

    boot.tmp.cleanOnBoot = true;
    zramSwap.enable = true;

    programs.nh = {
      enable = true;
      clean.enable = true;
      clean.extraArgs = "--keep-since 7d --keep 3";
      flake = cfg.flakePath;
    };

    environment.systemPackages = with pkgs; [
      dix
    ];

    system.autoUpgrade = {
      enable = true;
      flake = cfg.flakePath;
      dates = "*-*-* 02:00:00"; # Every day at 2am
      randomizedDelaySec = "45min";
    };

    # Enable flakes/nix-command.
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  };
}
