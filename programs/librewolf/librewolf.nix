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
            /* Hide tabs, nav bar, bookmarks, menubar and sidebar. Keep
               #TabsToolbar itself, because its buttonbox holds the window
               minimize, maximize and close buttons. */
            #TabsToolbar-customization-target,
            #new-tab-button,
            #alltabs-button,
            #toolbar-menubar,
            #nav-bar,
            #PersonalToolbar,
            #sidebar-box,
            #sidebar-main {
              visibility: collapse !important;
            }

            /* The empty toolbar is the drag area for the window. */
            #TabsToolbar {
              -moz-window-dragging: drag;
            }
          '';
        };
      };
    };
}
