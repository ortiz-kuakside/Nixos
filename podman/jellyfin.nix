{ config, pkgs, ... }:

{
   systemd.tmpfiles.rules = [
     "d /podman/app/jellyfin/config  0755 podman podman -"
     "d /podman/app/jellyfin/cache   0755 podman podman -"
     "d /podman/media                0755 podman podman -"
   ];

   virtualisation.oci-containers = {
     backend = "podman";
     containers.jellyfin = {
      image = "docker.io/jellyfin/jellyfin:latest";
      autoStart = true;
      podman.user = "podman";
      user = "0:0";
      extraOptions = [
        "--userns=keep-id"
      ];

      ports = [
        "8096:8096/tcp"
        "7359:7359/udp"
      ];

      volumes = [
        "/podman/app/jellyfin/config:/config:Z"
        "/podman/app/jellyfin/cache:/cache:Z"
        "/podman/media:/media:Z"
      ];

      environment = {
        TZ = "Europe/Madrid";
      };
     };
   };

   networking.firewall.allowedUDPPorts = [ 7359 ];
   networking.firewall.allowedTCPPorts = [ 8096 ];
}     
