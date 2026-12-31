{
  config,
  lib,
  pearlib,
  pkgs,
  ...
}:

let
  cfg = config.pear.system.secrets;
in
{
  options.pear.system.secrets = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = pearlib.profileEnabled "minimal";
      description = "GPG + gpg-agent + keyring integration.";
    };
  };

  config = lib.mkIf cfg.enable {
    # System-wide oo7 Secret Service (replaces gnome-keyring).
    services.oo7.enable = true;
    services.gnome.gnome-keyring.enable = lib.mkForce false;

    home-manager.users = pearlib.perUser (_: {
      programs.gpg.enable = true;

      services.gpg-agent = {
        enable = true;
        enableSshSupport = true;

        pinentry.package = if config.pear.desktop.enable then pkgs.pinentry-qt else pkgs.pinentry-curses;
      };

      services.gnome-keyring.enable = lib.mkForce false;
    });

    # Enable gpg + oo7 PAM hooks on the login stack.
    security.pam.services.login = {
      oo7.enable = true;
      gnupg.enable = true;
    };

    xdg.portal.config.niri = lib.mkIf config.pear.desktop.enable {
      "org.freedesktop.impl.portal.Secret" = lib.mkForce [ "oo7-portal" ];
    };

    pear.system.impermanence.users = pearlib.perUser (name: {
      persist.directories = [
        {
          directory = ".gnupg";
          mode = "0700";
        }
        {
          directory = ".local/share/keyrings";
          mode = "0700";
        }
      ];
    });
  };
}
