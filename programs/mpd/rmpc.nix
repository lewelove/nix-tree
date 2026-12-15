{ ... }:

{
  flake.nixosModules.rmpc = { pkgs, dotfiles, ... }: {
    environment.systemPackages = [ pkgs.rmpc ];

    hm = {
      file.".config/rmpc" = dotfiles.link ".config/rmpc";

      xdg.desktopEntries.rmpc = {
        name = "rmpc";
        genericName = "Music Player";
        comment = "Terminal client for the mpd music server";
        exec = "${pkgs.kitty}/bin/kitty --class rmpc --config ${dotfiles.dotfilesPath}/.config/kitty/rmpc.conf rmpc";
        icon = "audio-x-generic";
        terminal = false;
        categories = [ "AudioVideo" "Audio" "Player" ];
      };
    };
  };
}
