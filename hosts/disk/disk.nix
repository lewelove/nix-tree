{ inputs, self, ... }:

{
  flake.nixosConfigurations.disk = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs self; };
    modules = [
      inputs.disko.nixosModules.disko

      ./system.nix
      ./network.nix
      ./packages.nix
      ./hardware.nix
      ./nvidia.nix
      ./disko.nix
      ./home-manager.nix

      inputs.ungoogled.nixosModules.default
    ] ++ (with self.nixosModules; [
      # Core
      id
      dotfiles
      system

      # Modules
      cli-utils
      nix-ld
      theme
      devenv

      # Network
      v2raya

      # Scripts
      cliphist-copy
      rebuild
      change-wallpaper
      powermenu

      home-manager
      secrets
      web-apps

      bash
      fish
      starship
      mimeapps
      xremap
      fuzzel

      awww
      polkit-agent
      btop

      alacritty
      foot
      kitty
      mako
      audio

      git
      nvim-gui

      cliphist
      quickshell
      thunar

      datamile
      datamile-web-app
      listenbrainz

      chromium
      chromium-default
      chromium-lan

      bitwarden
      mpv
      rmpc
      imv

      hyprland
      pi
      ayugram
    ]);
  };
}
