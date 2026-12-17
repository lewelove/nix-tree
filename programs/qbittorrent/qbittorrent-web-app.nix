{ ... }:

{
  flake.nixosModules.qbittorrent-web-app = { config, ... }: {
    webApps.qbittorrent = {
      name = "qBittorrent";
      url = "http://127.0.0.1:8081";
      icon = "qbittorrent";
      instance = config.chromium.instances.lan.package;
    };
  };
}
