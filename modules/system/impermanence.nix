{
  config,
  inputs,
  lib,
  pearlib,
  utils,
  ...
}:

let
  cfg = config.pear.system.impermanence;
  rootDevice = config.fileSystems."/".device;
  rootDeviceUnit = "${utils.escapeSystemdPath rootDevice}.device";

  persistType = lib.types.submodule {
    freeformType = lib.types.attrsOf lib.types.anything;
    options = {
      directories = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
        description = "Directories to persist.";
      };
      files = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Files to persist.";
      };
    };
  };

  userOptions = {
    options = {
      persist = lib.mkOption {
        type = persistType;
        default = { };
        description = "Home-manager impermanence persistence configuration for this user. Gets mapped to home.persistence.\"/persist/home/\${name}\".";
      };
    };
  };
in
{
  imports = [
    inputs.impermanence.nixosModules.impermanence
  ];

  options.pear.system.impermanence = {
    enable = lib.mkEnableOption "impermanence service";

    persist = lib.mkOption {
      type = persistType;
      default = { };
      description = "System-wide impermanence persistence configuration. Gets mapped to environment.persistence.\"/persist\".";
    };

    users = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule userOptions);
      default = { };
    };
  };

  config = lib.mkIf cfg.enable {
    environment.persistence."/persist" = lib.mkMerge [
      {
        hideMounts = true;
        directories = [
          "/etc/ssh"
          "/var/lib/bluetooth"
          "/var/lib/nixos"
          "/var/lib/systemd/coredump"
          {
            directory = "/etc/NetworkManager/system-connections";
            mode = "0700";
          }
        ];
        files = [
          "/etc/machine-id"
        ];
      }
      cfg.persist
    ];

    home-manager.users = pearlib.perUser (name: {
      home.persistence."/persist" = lib.mkMerge [
        {
          hideMounts = true;
          directories = [
            "Downloads"
            "Music"
            "Pictures"
            "Documents"
            "Projects"
            "Videos"
          ];
          files = [
            ".screenrc"
          ];
        }
        cfg.users.${name}.persist
      ];
    });

    age.identityPaths = [ "/persist/etc/ssh/ssh_host_ed25519_key" ];

    programs.fuse.userAllowOther = true;

    security.sudo.extraConfig = ''
      Defaults lecture = never
    '';

    boot.initrd.systemd = {
      services.rollback = {
        description = "Rollback BTRFS root subvolume to a pristine state";
        requiredBy = [ "sysroot.mount" ];
        requires = [ rootDeviceUnit ];
        after = [
          rootDeviceUnit
          "local-fs-pre.target"
        ];
        before = [ "sysroot.mount" ];

        unitConfig.DefaultDependencies = false;
        serviceConfig.Type = "oneshot";
        script = ''
          mountpoint=/run/btrfs-root
          root="$mountpoint/root"
          archives="$mountpoint/old_roots"
          mkdir -p "$mountpoint"
          mount -o subvolid=5 ${lib.escapeShellArg rootDevice} "$mountpoint"
          trap 'umount "$mountpoint"' EXIT

          now=$(date +%s)
          if [[ -e "$root" ]]; then
              mkdir -p "$archives"
              sequence=0
              archive="$archives/root-$now-$sequence"
              while [[ -e "$archive" || -L "$archive" ]]; do
                  sequence=$((sequence + 1))
                  archive="$archives/root-$now-$sequence"
              done
              echo "Archiving root subvolume at $archive"
              mv -T --update=none-fail -- "$root" "$archive"
          fi

          cutoff=$((now - 30 * 24 * 60 * 60))
          shopt -s nullglob
          for archive in "$archives"/*; do
              [[ -d "$archive" && ! -L "$archive" ]] || continue
              name=''${archive##*/}
              if [[ "$name" =~ ^root-([1-9][0-9]{0,17})-[0-9]+$ ]]; then
                  archived_at=''${BASH_REMATCH[1]}
              # Remove following elif after all legacy timestamped archives have been deleted
              elif [[ "$name" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{1,2}_[0-9]{2}:[0-9]{2}:[0-9]{2}$ ]]; then
                  archived_at=$(stat -c %Y -- "$archive") || continue
              else
                  continue
              fi

              if (( archived_at < cutoff )); then
                  echo "Deleting archived root subvolume $archive"
                  btrfs subvolume delete --recursive -- "$archive" || echo "Could not delete $archive" >&2
              fi
          done

          btrfs subvolume create "$root"
        '';
      };
    };

    fileSystems."/persist".neededForBoot = true;
    fileSystems."/var/log".neededForBoot = true;
  };
}
