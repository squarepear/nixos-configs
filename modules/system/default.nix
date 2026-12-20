{ ... }:

{
  imports = [
    ./networking
    ./profiles
    ./virtualization

    ./bluetooth.nix
    ./audio.nix
    ./bootvine.nix
    ./core.nix
    ./fonts.nix
    ./impermanence.nix
    ./laptop.nix
    ./printing.nix
    ./secrets.nix
    ./secureboot.nix
    ./vendor.nix
  ];
}
