{ ... }:

{
  flake.nixosModules.mympd-web-app = { config, ... }: {
    webApps.mympd = {
      name = "myMPD";
      url = "http://192.168.1.101:666";
      icon = "mympd";
      instance = config.chromium.instances.lan.package;
    };
  };
}
