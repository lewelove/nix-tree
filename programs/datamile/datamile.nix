{ ... }:

{
  flake.nixosModules.datamile = { pkgs, id, dotfiles, ... }:
    let
      datamile-cmd = pkgs.writeShellScriptBin "datamile" ''
        case "$1" in
          ui)
            cd "/home/${id.user}/dev/datamile/web-app" && exec ${pkgs.bun}/bin/bun run dev
            ;;
          *)
            exec "/home/${id.user}/dev/datamile/target/release/datamile" "$@"
            ;;
        esac
      '';
    in
    {
      environment.systemPackages = [ pkgs.bun datamile-cmd ];

      # The units are user units, so they get the session PATH the terminal
      # has. A host with no login session needs linger to start the user
      # manager at boot; box sets it.
      hm = {
        systemd.user.services.datamile-server = {
          Unit = {
            Description = "Datamile backend server";
          };
          Service = {
            Type = "simple";
            WorkingDirectory = "/home/${id.user}";
            ExecStart = "${datamile-cmd}/bin/datamile server";
            Restart = "on-failure";
            RestartSec = "5s";
          };
          Install.WantedBy = [ "default.target" ];
        };

        systemd.user.services.datamile-interface = {
          Unit = {
            Description = "Datamile web interface";
            After = [ "datamile-server.service" ];
          };
          Service = {
            Type = "simple";
            WorkingDirectory = "/home/${id.user}";
            ExecStart = "${datamile-cmd}/bin/datamile interface";
            Restart = "on-failure";
            RestartSec = "5s";
          };
          Install.WantedBy = [ "default.target" ];
        };

        file.".config/datamile" = dotfiles.link ".config/datamile/new";
      };
    };
}
