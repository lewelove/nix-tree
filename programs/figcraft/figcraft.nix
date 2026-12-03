{ ... }:

{
  flake.nixosModules.figcraft = { pkgs, id, dotfiles, ... }:
    let
      runtimeLibs = with pkgs; [
        wayland
        wayland-protocols
        libxkbcommon
        libGL
        vulkan-loader
        libX11
        libXcursor
        libXi
        libXrandr
      ];

      figcraft = pkgs.writeShellScriptBin "figcraft" ''
        export WGPU_BACKEND="vulkan"
        export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath runtimeLibs}:/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
        exec "/home/${id.user}/dev/cloned/figcraft/target/release/figcraft" "$@"
      '';
    in
    {
      environment.systemPackages = [ figcraft ];

      hm = {
        file.".config/FigCraft" = dotfiles.link ".config/FigCraft";

        xdg.desktopEntries.figcraft = {
          name = "FigCraft";
          genericName = "Design Editor";
          comment = "Dev build of FigCraft";
          exec = "figcraft %F";
          icon = "ai.storyteller.figcraft";
          terminal = false;
          categories = [ "Graphics" ];
        };
      };
    };
}
