{ inputs, self, ... }:

{
  # Firefox-family browser with the same uBlock Origin settings as Chromium.
  flake.nixosModules.librewolf =
    { pkgs, lib, ... }:
    {
      imports = [ inputs.librewolf.nixosModules.default ];

      librewolf = {
        enable = true;

        instances.default = {
          extensions = [
            (self.lib.ublockOrigin {
              inherit pkgs lib;

              browser = "firefox";
              settings = import ../ublock-origin/_settings.nix;
            })
          ];
        };

        # Local web apps: own profile, no extra extensions, no browser chrome.
        # Calls forward to the running process so several apps share it.
        instances.local = {
          desktopEntry = false;
          forward = true;
          userChrome = ''
            #navigator-toolbox,
            #sidebar-box,
            #sidebar-main {
              visibility: collapse !important;
            }
          '';
        };
      };
    };
}
