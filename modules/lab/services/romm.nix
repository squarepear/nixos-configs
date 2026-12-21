{
  config,
  lib,
  ...
}:

let
  cfg = config.pear.lab.service.romm;
  romm = config.services.romm;
  domain = "emu.hl.pear.cx";
  proxyPort = 8130;
  proxyHeaders = {
    recommendedProxySettings = lib.mkForce false;
    extraConfig = ''
      proxy_set_header Host $host;
      proxy_set_header X-Forwarded-For $http_x_forwarded_for;
      proxy_set_header X-Forwarded-Proto https;
      proxy_set_header X-Forwarded-Host $host;
    '';
  };
in
{
  options.pear.lab.service.romm.enable = lib.mkEnableOption "RomM ROM manager";

  config = lib.mkMerge [
    {
      pear.lab.proxyRoutes.romm = {
        subdomain = "emu";
        port = proxyPort;
        loopback = true;
      };
    }
    (lib.mkIf cfg.enable {
      age.secrets.lab-romm-providers.file = ../../../secrets/lab/romm-providers.age;

      fileSystems."${romm.dataDir}/library" = {
        device = "/mnt/main-pool/media/games/emu";
        fsType = "none";
        options = [ "bind" ];
        depends = [ "/mnt/main-pool" ];
      };

      services.romm = {
        enable = true;
        port = 8131;
        nginx.virtualHost = domain;
        environmentFile = config.age.secrets.lab-romm-providers.path;
        extraEnvironment = {
          HASHEOUS_API_ENABLED = "true";
          HLTB_API_ENABLED = "true";
          ROMM_BASE_URL = "https://${domain}";
          ROMM_SESSION_SECURE_COOKIE = "true";
        };
      };

      services.nginx.virtualHosts.${domain} = {
        listen = [
          {
            addr = "127.0.0.1";
            port = proxyPort;
          }
        ];
        locations = lib.genAttrs [
          "/api"
          "/openapi.json"
          "~ ^/(ws|netplay)"
        ] (_: proxyHeaders);
      };
    })
  ];
}
