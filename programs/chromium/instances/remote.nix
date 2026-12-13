{ ... }:

{
  # Browser the agent in `box` drives over the DevTools protocol.
  # Chromium binds remote debugging to 127.0.0.1 only, and QEMU user
  # networking maps the guest's 10.0.2.2 to the host loopback, so box
  # reaches it at http://10.0.2.2:9222 with no firewall port open.
  flake.nixosModules.chromium-remote =
    { pkgs, lib, config, ... }:
    let
      # Reuse the default instance's uBlock, so both browsers share one set of
      # filters and one managed policy instead of drifting apart.
      ublock-origin = lib.findFirst (
        extension: extension.name == "ublock-origin"
      ) null config.chromium.instances.default.extensions;
      # Unpacked extension, loaded straight from the store. No managed policy,
      # so a bare package is all the option needs.
      ai-studio-export = pkgs.runCommand "ai-studio-export-1.0" { } ''
        mkdir -p $out
        cp -r ${../extensions/ai-studio-export}/. $out/
        ${pkgs.jq}/bin/jq -e . $out/manifest.json > /dev/null
      '';
    in
    {
      chromium.instances.remote = {
        # Same proxy as the default instance, so Google is reachable.
        proxy = "socks5://127.0.0.1:20170";

        # Launched on demand, never at boot: no systemd unit.
        backgroundService = false;
        desktopEntry = true;

        extensions = [ ai-studio-export ] ++ lib.optional (ublock-origin != null) ublock-origin;

        extraArgs = [
          "--remote-debugging-port=9222"
          # The DevTools frontend opens its WebSocket from a page origin.
          "--remote-allow-origins=*"
        ];
      };
    };
}
