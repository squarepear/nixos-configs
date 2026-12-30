{ inputs, pkgs, ... }:

{
  imports = [
    inputs.nixos-hardware.nixosModules.apple-t2

    ./config.nix
    ./hardware-configuration.nix
    ./disks.nix
  ];

  disko.devices.disk.main.device = "/dev/disk/by-id/nvme-APPLE_SSD_AP0512N_C029475004XNGY318";

  hardware.apple-t2 = {
    kernelChannel = "latest";
    firmware.enable = true;
  };

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernelPatches = [
      {
        name = "acpica-pci-bridge-bus-number";
        patch = pkgs.fetchurl {
          url = "https://raw.githubusercontent.com/kaiT2en/KaiT2en-NixOS/6170869b25c1e98d688a65822ff62b5e89c6e7bb/patches/currently-testing/titan-ridge-runtime-pm/0001-ACPICA-Derive-the-bus-number-of-PCI-bridges-from-the.patch";
          hash = "sha256-mUI1ON3TPEb8dw76lbBWlhhhZ4Cj+oPS2CdabegUaA0=";
        };
      }
    ];
    kernelParams = [
      "resume_offset=533760"
      "pci=noaer"
    ];
    resumeDevice = "/dev/disk/by-label/nixos";
  };

  networking.hostName = "kyurem";
}
