{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.tailscale.personal;
  package = config.services.tailscale.package;
  socket = "/run/tailscale-personal/tailscaled.sock";
in
{
  options.my.tailscale.personal.enable =
    lib.mkEnableOption "a second Tailscale instance for the personal tailnet";

  config = lib.mkMerge [
    {
      my.persistence.directories = [ "/var/lib/tailscale" ];
      networking.firewall.trustedInterfaces = [ config.services.tailscale.interfaceName ];

      services.tailscale = {
        enable = true;
        extraSetFlags = [
          "--accept-routes"
        ];
      };
    }
    (lib.mkIf cfg.enable {
      my.persistence.directories = [ "/var/lib/tailscale-personal" ];
      networking.firewall.allowedUDPPorts = [ 41642 ];

      environment.systemPackages = [
        (pkgs.writeShellScriptBin "tailscale-personal" ''
          exec ${package}/bin/tailscale --socket=${socket} "$@"
        '')
      ];

      systemd.services.tailscaled-personal = {
        description = "Tailscale personal tailnet";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        wantedBy = [ "multi-user.target" ];
        stopIfChanged = false;

        postStart = ''
          ${package}/bin/tailscale --socket=${socket} set \
            --hostname=${lib.escapeShellArg "${config.networking.hostName}-personal"} \
            --accept-dns=false --accept-routes=false --netfilter-mode=off \
            --ssh=false --shields-up=false --operator=perchun
        '';

        serviceConfig = {
          Type = "notify";
          ExecStart = "${package}/bin/tailscaled --tun=userspace-networking --socks5-server=localhost:1055 --outbound-http-proxy-listen=localhost:1055 --port=41642 --statedir=/var/lib/tailscale-personal --socket=${socket}";
          Restart = "on-failure";
          RuntimeDirectory = "tailscale-personal";
          RuntimeDirectoryMode = "0755";
          StateDirectory = "tailscale-personal";
          StateDirectoryMode = "0700";
          NoNewPrivileges = true;
          CapabilityBoundingSet = "";
          ProtectHome = true;
          ProtectSystem = "strict";
          PrivateTmp = true;
        };
      };
    })
  ];
}
