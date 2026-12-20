{
  description = "NixOS configuration";

  inputs = {
 
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";

    nixvim.url = "github:nix-community/nixvim";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";

    # UI/UX related packages and modules
    niri.url = "github:epireyn/niri-flake";
    niri.inputs.nixpkgs.follows = "nixpkgs";
    niri.inputs.nixpkgs-stable.follows = "nixpkgs";
    niri.inputs.xwayland-satellite-stable.follows = "xwayland-satellite";
    niri.inputs.xwayland-satellite-unstable.follows = "xwayland-satellite";

    xwayland-satellite.url = "github:Supreeeme/xwayland-satellite";
    xwayland-satellite.flake = false;

    # Disk and boot management tools
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    impermanence.url = "github:nix-community/impermanence";
    impermanence.inputs.nixpkgs.follows = "nixpkgs";
    impermanence.inputs.home-manager.follows = "home-manager";
    lanzaboote.url = "github:nix-community/lanzaboote/v1.2.0";
    lanzaboote.inputs.nixpkgs.follows = "nixpkgs";
    bootvine.url = "git+https://codeberg.org/wvhulle/bootvine?ref=refs/tags/v0.5.0";
    bootvine.inputs.nixpkgs.follows = "nixpkgs";

    # Homelab related modules and packages
    copyparty.url = "github:9001/copyparty";
    copyparty.inputs.nixpkgs.follows = "nixpkgs";

    # AI stuff to try out
    charmbracelet.url = "github:charmbracelet/nur";
    charmbracelet.inputs.nixpkgs.follows = "nixpkgs";

    # Hardware-specific NixOS modules (raspberry-pi-4, gigabyte-b550, etc.)
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs:
    let
      hosts = import ./hosts/info.nix;
    in
    {
      nixosConfigurations =
        let
          mkSystem =
            name: info:
            inputs.nixpkgs.lib.nixosSystem {
              system = info.arch;
              modules = [
                ./hosts/${name}
                ./hosts/users.nix
                ./lib
                ./modules
                ./pkgs
              ];

              specialArgs = {
                inherit inputs;
              };
            };

          # Creates a set of systems with the given names
          mkSystems = hosts: builtins.mapAttrs mkSystem hosts;
        in
        mkSystems hosts;

      formatter.x86_64-linux = inputs.nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
    };
}
