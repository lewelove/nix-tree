{ ... }:

{
  flake.nixosModules.cinnamon = { lib, pkgs, ... }: {
    services = {
      # LightDM + XWayland: Cinnamon's module still drives the greeter and the
      # X11 session, and Wayland Cinnamon needs XWayland for legacy apps.
      xserver.enable = true;

      desktopManager.cinnamon.enable = true;
      cinnamon.apps.enable = true;

      # Mint 27 defaults are Wayland now; a host can pin the X11 session with
      # services.displayManager.defaultSession = "cinnamon".
      displayManager.defaultSession = lib.mkDefault "cinnamon-wayland";

      # The Cinnamon mixer and sound applet read PipeWire.
      pipewire = {
        enable = true;
        alsa.enable = true;
        pulse.enable = true;
      };
    };

    # Trim the Mint app set this desktop pulls in.
    environment.cinnamon.excludePackages = with pkgs; [
      bulky
      warpinator
      superlight
      gucharmap
    ];

    # Mint look with cheap window effects.
    services.desktopManager.cinnamon.extraGSettingsOverrides = ''
      [org.cinnamon]
      favorite-apps=['firefox.desktop', 'nemo.desktop', 'pix.desktop', 'xreader.desktop']
      desktop-effects-close='fade'
      desktop-effects-map='fade'
      desktop-effects-minimize='fade'
      window-effect-speed=2
      startup-animation=false

      [org.cinnamon.desktop.interface]
      font-name='Ubuntu 11'
    '';

    fonts.packages = with pkgs; [
      noto-fonts-color-emoji
      # Alacritty's config names this font explicitly.
      commit-mono
      nerd-fonts.commit-mono
    ];
  };
}
