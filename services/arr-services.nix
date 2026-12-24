{ config, pkgs, ... }:

{
  # ---------------------------------------------------------
  # 1. USUARIOS, GRUPOS Y CARPETAS COMPARTIDAS
  # ---------------------------------------------------------
  users.groups.media = {};

  users.users.jellyfin.extraGroups = [ "media" "video" "render" ];
  users.users.lidarr.extraGroups   = [ "media" ];
  users.users.sonarr.extraGroups   = [ "media" ];
  users.users.radarr.extraGroups   = [ "media" ];

  users.users.qbittorrent = {
    isSystemUser = true;
    group = "media";
    home = "/var/lib/qbittorrent";
    createHome = true;
  };

  systemd.tmpfiles.rules = [
    "d /srv/media 2775 root media - -"
    "d /srv/media/torrents 2775 qbittorrent media - -"
    "d /srv/media/music 2775 lidarr media - -"
    "d /srv/media/tv 2775 sonarr media - -"
    "d /srv/media/movies 2775 radarr media - -"
    "d /srv/app/Jellyfin/config 2755 root media - -"
    "d /srv/app/Jellifin/cache  2775 root media - -"
  ];

  # ---------------------------------------------------------
  # 2. ACELERACIÓN POR HARDWARE (GPU INTEL)
  # ---------------------------------------------------------
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      intel-vaapi-driver
      vpl-gpu-rt
    ];
  };

  # ---------------------------------------------------------
  # 3. SERVICIOS *ARR Y JELLYFIN
  # ---------------------------------------------------------
  services.jellyfin = {
    enable = true;
    openFirewall = true; # 8096 + descubrimiento local
    user = "jellyfin";
    group = "media";
    forceEncodingConfig = false;
    configDir = "/srv/app/Jellyfin/config";
    cacheDir = "/srv/app/Jellyfin/cache";
    dataDir =  "/srv/media";
  };

  services.lidarr = {
    enable = true;
    openFirewall = true; # 8686
    user = "lidarr";
    group = "media";
  };

  services.sonarr = {
    enable = true;
    openFirewall = true; # 8989
    user = "sonarr";
    group = "media";
  };

  services.radarr = {
    enable = true;
    openFirewall = true; # 7878
    user = "radarr";
    group = "media";
  };

  services.prowlarr = {
    enable = true;
    openFirewall = true; # 9696
  };

  # ---------------------------------------------------------
  # 4. QBITTORRENT-NOX (WebUI 8080 / BitTorrent 6881)
  # ---------------------------------------------------------
  networking.firewall.allowedTCPPorts = [ 8080 6881 ];
  networking.firewall.allowedUDPPorts = [ 6881 ];

  systemd.services.qbittorrent = {
    description = "qBittorrent-nox daemon";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      User = "qbittorrent";
      Group = "media";
      UMask = "0002";
      ExecStart = "${pkgs.qbittorrent-nox}/bin/qbittorrent-nox --webui-port=8080 --profile=/var/lib/qbittorrent";
      Restart = "on-failure";
    };
  };
}
