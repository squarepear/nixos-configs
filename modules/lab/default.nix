{
  config,
  lib,
  pearlib,
  ...
}:

let
  cfg = config.pear.system.lab;
  labCfg = config.pear.lab;
  hostname = config.networking.hostName;
in
{
  imports = [
    ../../hosts/pearlab.nix
    ./services/copyparty.nix
    ./services/alertmanager.nix
    ./services/dash.nix
    # ./services/forgejo.nix
    ./services/grafana.nix
    ./services/home-assistant.nix
    ./services/immich.nix
    ./services/jellyfin.nix
    ./services/music-assistant.nix
    ./services/node-exporter.nix
    ./services/ntfy.nix
    ./services/prometheus.nix
    ./services/reverse-proxy.nix
    ./services/romm.nix
    ./services/wyoming.nix
  ];

  options.pear.system.lab = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = pearlib.profileEnabled "pearlab";
      description = "Whether to enable the homelab environment.";
    };
  };

  options.pear.lab = {
    services = lib.mkOption {
      type = lib.types.attrsOf (lib.types.listOf lib.types.str);
      default = { };
      description = "Map of host names to the list of services they run.";
    };

    proxyRoutes = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            subdomain = lib.mkOption {
              type = lib.types.str;
              description = "Subdomain under the lab root domain.";
            };
            port = lib.mkOption {
              type = lib.types.port;
              description = "Port the service listens on.";
            };
            loopback = lib.mkOption {
              type = lib.types.bool;
              default = false;
              description = "Whether the service listens on the reverse proxy host's loopback interface.";
            };
          };
        }
      );
      default = { };
      description = "Map of service name to proxy metadata, auto-collected from enabled services.";
    };
  };

  config = lib.mkIf cfg.enable {
    pear.lab.service = lib.genAttrs (labCfg.services.${hostname} or [ ]) (_: {
      enable = true;
    });
  };
}
