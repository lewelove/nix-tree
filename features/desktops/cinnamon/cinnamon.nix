{ ... }:

{
  flake.nixosModules.cinnamon = { lib, pkgs, ... }: {
    services = {
      # LightDM + XWayland: Cinnamon's module still drives the greeter and the
      # X11 session, and Wayland Cinnamon needs XWayland for legacy apps.
      xserver.enable = true;

      desktopManager.cinnamon.enable = true;
      cinnamon.apps.enable = true;

      # Wayland Cinnamon draws a broken pointer on the blr GPU. X11 hands the
      # cursor to the X server instead of the compositor. A host with a GPU
      # that works under Wayland can pin "cinnamon-wayland" instead.
      displayManager.defaultSession = lib.mkDefault "cinnamon";

      # The Cinnamon mixer and sound applet read PipeWire.
      pipewire = {
        enable = true;
        alsa.enable = true;
        pulse.enable = true;
      };
    };

    # Clipboard access for scripts, the X11 counterpart of wl-clipboard.
    # Cinnamon already copies and pastes between apps without it.
    #
    # Display saturation for the AMD panel. The tool writes the color matrix
    # of the X11 output, so it works in the X11 session only. A Wayland
    # compositor keeps that matrix to itself.
    environment.systemPackages = with pkgs; [
      xclip
      vibrantlinux
    ];

    # Trim the Mint app set this desktop pulls in.
    environment.cinnamon.excludePackages = with pkgs; [
      bulky
      warpinator
      superlight
      gucharmap
    ];

    # Mint look with cheap window effects, plus the blr keyboard and idle
    # settings. The idle timer stays off, so the screensaver never starts on
    # its own. Lid close stays suspend.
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

      [org.cinnamon.desktop.input-sources]
      sources=[('xkb', 'ru'), ('xkb', 'us')]
      xkb-options=['grp:alt_shift_toggle']

      # No lock screen and no blanking on idle: the session idle timer stays off,
      # so the screensaver never starts on its own.
      [org.cinnamon.desktop.session]
      idle-delay=0

      [org.cinnamon.desktop.screensaver]
      idle-activation-enabled=false
      lock-enabled=false

      # No screen dim, no lock after resume.
      [org.cinnamon.settings-daemon.plugins.power]
      idle-dim-ac=false
      idle-dim-battery=false
      lock-on-suspend=false
      sleep-inactive-ac-type='nothing'
      sleep-inactive-battery-type='nothing'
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
  };
}
