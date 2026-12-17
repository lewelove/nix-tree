{ config, lib, ... }:

{
  # Local web apps on this host run in the LibreWolf local instance instead of
  # Chromium.
  webApps.datamile = {
    browser = lib.mkForce "firefox";
    instance = lib.mkForce config.librewolf.instances.local.package;
  };

  webApps.datamile-dev = {
    browser = lib.mkForce "firefox";
    instance = lib.mkForce config.librewolf.instances.local.package;
  };

  webApps.v2raya = {
    browser = lib.mkForce "firefox";
    instance = lib.mkForce config.librewolf.instances.local.package;
  };
}
