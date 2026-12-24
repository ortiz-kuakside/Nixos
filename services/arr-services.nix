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
    "d /Library/Media 2775 root media - -"
    "d /Library/torrents 2775 qbittorrent media - -"
    "d /Library/Media/Musica 2775 lidarr media - -"
    "d /Library/Media/Peliculas 2775 radarr media - -"
    "d /Library/Media/Series 2775 sonarr media - -"
    "d /Library/app/Jellifin/cache  2775 jellyfin media - -"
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
    cacheDir = "/Library/app/Jellifin/cache";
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

  services.qbittorrent = {
    enable = true;
    user = "qbittorrent";
    group = "media";
    profileDir = "/var/lib/qbittorrent";
    webuiPort = 8080;
    serverConfig = {
      BitTorrent.Session.DefaultSavePath = "/Library/torrents";
      Preferences.WebUI = {
        Username = "admin";
        Password_PBKDF2 = "@ByteArray(ia3okgZJVSTgcWpvap/ppw==:Ts3DA5rIt5J4oYCGsQahvF5VCJVqeBX9VnIIQK5O+VwEnME/K9RJGzp+5r6weSr8gzCriek6X+Z9laBAUQ365A==)";
      };
    };
  };

  systemd.services.qbittorrent.serviceConfig.UMask = "0002";
}
