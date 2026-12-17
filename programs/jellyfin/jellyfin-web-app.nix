{ ... }:

{
  flake.nixosModules.jellyfin-web-app = { config, ... }: {
    webApps.jellyfin = {
      name = "Jellyfin";
      url = "http://192.168.1.100:8096";
      icon = "jellyfin";
      instance = config.chromium.instances.lan.package;
    };
  };
}
