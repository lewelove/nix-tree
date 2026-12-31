{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    microvm = {
      url = "github:astro/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak";

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    ungoogled = {
      url = "github:lewelove/ungoogled-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    librewolf = {
      url = "github:lewelove/librewolf-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];

      imports = (map (inputs.import-tree.filterNot (path:
        inputs.nixpkgs.lib.hasInfix "show-desktop/devenv.nix" (toString path)
      )) [
        ./core
        ./features
        ./programs
        ./scripts
        ./secrets
      ]) ++ [
        (inputs.import-tree.filter (path:
          let
            base = builtins.baseNameOf (toString path);
            parent = builtins.baseNameOf (builtins.dirOf (toString path));
          in
            base == "${parent}.nix"
        ) ./hosts)
      ];
    };
}
