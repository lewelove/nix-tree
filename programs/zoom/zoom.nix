{ inputs, ... }:

{
  flake.nixosModules.zoom = { ... }: {
    imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];

    services.flatpak.enable = true;
    services.flatpak.packages = [
      "us.zoom.Zoom"
    ];
  };
}
