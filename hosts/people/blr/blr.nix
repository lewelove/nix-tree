{ inputs, self, ... }:

{
  flake.nixosConfigurations.blr = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs self; };
    modules = [
      inputs.disko.nixosModules.disko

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

      # Desktop
      cinnamon
      alacritty
      nvim-gui
      zen-browser
      bitwarden

      # Agent
      pi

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
