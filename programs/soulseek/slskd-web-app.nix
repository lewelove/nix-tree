{ ... }:

{
  flake.nixosModules.slskd-web-app = { config, ... }: {
    webApps.slskd = {
      name = "Soulseek";
      url = "http://192.168.1.100:5030";
      instance = config.chromium.instances.lan.package;
    };
  };
}
