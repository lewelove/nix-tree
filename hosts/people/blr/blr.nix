{ inputs, self, ... }:

{
  flake.nixosConfigurations.blr = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs self; };
    modules = [
      inputs.disko.nixosModules.disko
      inputs.ungoogled.nixosModules.default

      ./system.nix
      ./network.nix
      ./hardware.nix
      ./disko.nix
      ./packages.nix
      ./home-manager.nix
      ./web-apps.nix
    ] ++ (with self.nixosModules; [
      # Core
      id
      dotfiles
      system
      cli-utils
      home-manager
      secrets

      # Shell
      fish
      starship
      devenv
      python
      web-apps

      # Desktop
      cosmic
      cosmic-show-desktop
      chromium
      chromium-default
      chromium-lan
      librewolf
      alacritty
      kitty
      nvim-gui
      zen-browser
      bitwarden
      datamile
      datamile-service
      datamile-web-app
      ayugram

      # Music
      mpd
      rmpc
      listenbrainz

      # Agent
      pi
      paseo

      # Network
      v2raya
      v2raya-web-app

      # Admin
      git
      btop

      # Scripts
      rebuild
      try
    ]);
  };
}
