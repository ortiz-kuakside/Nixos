{ config, pkg , ...}:
{
  users.users.podman = {
   isNormalUser = true;
   home = "/var/lib/podman";
   createHome = true;
   linger = true;
   group = "podman";
   extraGroups = [ "video" "render"];
};

users.groups.podman = {};

virtualisation.podman = {
  enable = true;
  dockerCompat = true;
  defaultNetwork.settings.dns.enabled = true;
  };
}
