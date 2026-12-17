{ ... }:

{
  flake.nixosModules.navidrome-web-app = { config, ... }: {
    webApps.navidrome = {
      name = "Navidrome";
      url = "https://navidrome.lewelaboratory.duckdns.org";
      instance = config.chromium.instances.lan.package;
    };
  };
}
