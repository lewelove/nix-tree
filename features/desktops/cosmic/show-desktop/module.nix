{ ... }:

{
  flake.nixosModules.cosmic-show-desktop = { pkgs, ... }:
    let
      package = pkgs.rustPlatform.buildRustPackage {
        pname = "cosmic-show-desktop";
        version = "0.1.0";
        src = ./.;
        cargoLock.lockFile = ./Cargo.lock;
        nativeBuildInputs = [ pkgs.pkg-config ];
        buildInputs = [ pkgs.wayland ];
        postInstall = ''
          install -Dm644 ${./cosmic-show-desktop.desktop} \
            "$out/share/applications/cosmic-show-desktop.desktop"
        '';
      };
    in
    {
      environment.systemPackages = [ package ];

      hm.xdg.configFile."cosmic/com.system76.CosmicSettings.Shortcuts/v1/custom".text = ''
        {
            (modifiers: [Super], key: "d"): Spawn("cosmic-show-desktop --minimize"),
        }
      '';
    };
}
