{ ... }:

{
  flake.nixosModules.datamile-web-app = { config, ... }: {
    webApps.datamile = {
      name = "Datamile";
      url = "http://localhost:4173";
      icon = "datamile";
      instance = config.chromium.instances.lan.package;
    };

    webApps.datamile-dev = {
      name = "Datamile Dev";
      url = "http://localhost:5173";
      icon = "datamile";
      instance = config.chromium.instances.lan.package;
    };
  };
}
