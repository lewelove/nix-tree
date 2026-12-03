{ ... }:

{
  flake.nixosModules.qbittorrent-web-app = { ... }: {
    webApps.qbittorrent = {
      name = "qBittorrent";
      url = "http://127.0.0.1:8081";
      icon = "qbittorrent";
      browser = "chromium-lan";
    };
  };
}
