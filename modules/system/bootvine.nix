{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

{
  imports = [ inputs.bootvine.nixosModules.default ];

  options.pear.system.bootvine.enable = lib.mkEnableOption "Bootvine with kmscon";

  config = lib.mkIf config.pear.system.bootvine.enable {
    services.bootvine = {
      enable = true;
      kmscon.enable = true;
    };
    services.kmscon = {
      useXkbConfig = lib.mkDefault true;
      config.font-name = lib.mkDefault "CaskaydiaCove Nerd Font Mono";
    };
    fonts.packages = [ pkgs.nerd-fonts.caskaydia-cove ];
  };
}
