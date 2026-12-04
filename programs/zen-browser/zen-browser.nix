{ self, ... }:

{
  flake.nixosModules.zen-browser = { ... }: {
    hm = { inputs, pkgs, lib, ... }: let
      ublockOrigin = self.lib.ublockOrigin {
        inherit pkgs lib;

        filters = (inputs.ungoogled.lib.mkExtensions {
          inherit pkgs lib;
          settings.ublock-origin = import ../ublock-origin/_settings.nix;
        }).ublock-origin.filters;
      };
    in {
      imports = [ inputs.zen-browser.homeModules.beta ];

      programs.zen-browser = {
        enable = true;

        policies = ublockOrigin.policies.zen;

        profiles.default.presets.betterfox.enable = true;
        profiles.default.presets.arkenfox.enable = true;
      };
    };
  };
}
