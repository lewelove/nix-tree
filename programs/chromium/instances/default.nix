{ inputs, self, ... }:

{
  # The browser every host gets: the proxy and our three extensions. blr reaches
  # the same SOCKS port through v2raya.
  flake.nixosModules.chromium-default =
    { pkgs, lib, ... }:
    let
      extensions = inputs.ungoogled.lib.mkExtensions {
        inherit pkgs lib;

        settings.sponsorblock.alreadyInstalled = true;
      };

      ublock-origin = self.lib.ublockOrigin {
        inherit pkgs lib;

        browser = "chromium";
        settings = import ../../ublock-origin/_settings.nix;
      };
    in
    {
      chromium.instances.default = {
        # proxy = "socks5://127.0.0.1:20170";

        extensions = [
          ublock-origin
          extensions.sponsorblock
          extensions.youtube-theater
        ];
      };
    };
}
