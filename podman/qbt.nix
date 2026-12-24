{ config , pkgs , ... }:

{
   systemd.tmpfiles.rules = [
     "d /podman/app/qbt/config  0755 podman podman -"
     "d /podman/torrents        0755 podman podman -"
   ];
  
   virtualisation.oci-containers = {
     containers.qbittorrent = {
       image = "lscr.io/linuxserver/qbittorrent:latest";
       autoStart = true;
       podman.user = "podman";
       
       ports = [
          "8080:8080/tcp"
          "6881:6881/tcp"
          "6881:6881/udp"
       ];

       volumes = [
          "/podman/app/qbt/config:/config:Z"
          "/podman/torrents:/downloads:Z"
       ];

       environment = {
          PUID="1001";
          TZ = "Europe/Madrid";
          WEBUI_PORT = "8080";
          TORRENTING_PORT = "6881";
       };
    };
    };

    networking.firewall = {
        allowedTCPPorts = [ 6881 ];
        allowedUDPPorts = [ 6881 ];
    };
 
}

