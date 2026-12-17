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

      # Desktop
      cinnamon
      chromium
      chromium-default
      librewolf
      alacritty
      kitty
      nvim-gui
      zen-browser
      bitwarden
      datamile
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

      # Admin
      git
      btop

      # Scripts
      rebuild
      try
    ]);
  };
}
