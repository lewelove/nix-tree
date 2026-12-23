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

    # Page Up and Page Down change the volume of the default sink with wpctl,
    # the same commands the Hyprland config uses. Cinnamon grabs these keys, so
    # a focused program no longer gets Page Up and Page Down. A held key does
    # not repeat because Cinnamon ignores auto-repeat for custom keybindings.
    # The XF86 keys keep the Cinnamon volume handling and its volume bar.
    #
    # These are dconf user values, not gsettings overrides. A gsettings
    # override cannot fill a custom keybinding: the custom-keybinding schema
    # has no fixed path, and in an override file the colon means a per-desktop
    # value, not a schema path.
    # This is a home-manager module, so its `lib` has the gvariant helpers.
    hm = { lib, ... }: {
      dconf.settings = {
        # Same key repeat as the Hyprland config: 200 ms delay and 42 keys per
        # second. Cinnamon stores the gap between keys in milliseconds, so
        # 1000 / 42 gives 24 ms. The schema type is unsigned, so each number
        # needs mkUint32.
        "org/cinnamon/desktop/peripherals/keyboard" = {
          delay = lib.hm.gvariant.mkUint32 200;
          repeat-interval = lib.hm.gvariant.mkUint32 24;
        };

        "org/cinnamon/desktop/keybindings" = {
          # Cinnamon binds Super+L to its Looking Glass tool by default. Clear
          # that binding so Super+L reaches the MPD custom binding below.
          looking-glass-keybinding = [ ];
          custom-list = [ "custom0" "custom1" "custom2" ];
        };
        "org/cinnamon/desktop/keybindings/custom-keybindings/custom0" = {
          name = "Volume down";
          command = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 3%-";
          binding = [ "Next" ];
        };
        "org/cinnamon/desktop/keybindings/custom-keybindings/custom1" = {
          name = "Volume up";
          command = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 3%+";
          binding = [ "Prior" ];
        };
        "org/cinnamon/desktop/keybindings/custom-keybindings/custom2" = {
          name = "MPD play and pause";
          command = "rmpc togglepause";
          binding = [ "<Super>l" ];
        };
      };
    };

    fonts.packages = with pkgs; [
      noto-fonts-color-emoji
      # Alacritty's config names this font explicitly.
      commit-mono
      nerd-fonts.commit-mono
    ];
  };
}
