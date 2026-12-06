{
  my.persistence.directories = [ "/var/lib/tailscale" ];

  services.tailscale = {
    enable = true;
    extraSetFlags = [
      "--accept-routes"
    ];
  };
}
