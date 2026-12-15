{ inputs, ... }:

{
  # The browser every host gets: the proxy and our three extensions. blr reaches
  # the same SOCKS port through v2raya.
  flake.nixosModules.chromium-default =
    { pkgs, lib, ... }:
    let
      extensions = inputs.ungoogled.lib.mkExtensions {
        inherit pkgs lib;

        settings = {
          ublock-origin = import ../../ublock-origin/_settings.nix;
          sponsorblock = {
            alreadyInstalled = true;
          };
        };
      };
    in
    {
      chromium.instances.default = {
        # proxy = "socks5://127.0.0.1:20170";

        extensions = [
          extensions.ublock-origin
          extensions.sponsorblock
          extensions.youtube-theater
        ];
      };
    };
}
