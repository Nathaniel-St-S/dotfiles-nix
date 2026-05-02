{ ... }:
{
  # Virtual Machines
  virtualisation.containers.enable = true;
  virtualisation.oci-containers.backend = "podman";

  virtualisation = { 
    podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings.dns_enabled = true;
    };
  };

  # Homarr Dashboard
  virtualisation.oci-containers.containers.homarr = {
    image = "ghcr.io/ajnart/homarr:latest";
    autoStart = true;

    ports = [
      "7575:7575"
    ];

    volumes = [
      "/var/lib/homarr/configs:/app/data/configs"
      "/var/lib/homarr/icons:/app/public/icons"
      "/var/lib/homarr/data:/data"
    ];

    environment = {
      TZ = "America/New_York";
    };
  };

  virtualisation.oci-containers.containers.jellyseerr = {
    image = "fallenbagel/jellyseerr:latest";
    autoStart = true;

    ports = [
      "5055:5055"
    ];

    volumes = [
      "/var/lib/jellyseerr:/app/config"
    ];

    environment = {
      LOG_LEVEL = "info";
    };
  };

  virtualisation.oci-containers.containers.kavita = {
    image = "jvmilazz0/kavita:latest";
    autoStart = true;

    ports = [
      "5000:5000"
    ];

    volumes = [
      "/var/lib/kavita:/kavita/config"
      "/srv/media:/books"
      "/srv/media:/comics"
    ];

    environment = {
      TZ = "America/New_York";
    };

    extraOptions = [
      "--userns=keep-id"
    ];
  };

  virtualisation.oci-containers.containers.navidrome = {
    image = "deluan/navidrome:latest";
    autoStart = true;

    ports = [
      "4533:4533"
    ];

    volumes = [
      "/srv/media/music:/music:ro"
      "/var/lib/navidrome:/data"
    ];

    environment = {
      ND_MUSICFOLDER = "/music";
      ND_DATAFOLDER = "/data";
      ND_SCANSCHEDULE = "1h";
      ND_LOGLEVEL = "info";
      ND_BASEURL = "";
      TZ = "America/New_York";
    };
  };

  virtualisation.oci-containers.containers.flaresolverr = {
    image = "ghcr.io/flaresolverr/flaresolverr:latest";
    autoStart = true;

    ports = [
      "8191:8191"
    ];

    environment = {
      LOG_LEVEL = "info";
      LOG_HTML = "false";
      CAPTCHA_SOLVER = "none";
      TZ = "America/New_York";
    };

    extraOptions = [
      "--dns=1.1.1.1"
        "--dns=8.8.8.8"
    ];
  };
}
