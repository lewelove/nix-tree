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

      systemd.services.datamile-server = {
        description = "Datamile backend server";
        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" ];

        environment.HOME = "/home/${id.user}";

        serviceConfig = {
          Type = "simple";
          User = id.user;
          Group = "users";
          WorkingDirectory = "/home/${id.user}";
          ExecStart = "${datamile-cmd}/bin/datamile server";
          Restart = "on-failure";
          RestartSec = 5;
        };
      };

      systemd.services.datamile-interface = {
        description = "Datamile web interface";
        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" "datamile-server.service" ];

        # The interface config runs bun through d.system, so bun must be on PATH.
        path = [ pkgs.bun ];
        environment.HOME = "/home/${id.user}";

        serviceConfig = {
          Type = "simple";
          User = id.user;
          Group = "users";
          WorkingDirectory = "/home/${id.user}";
          ExecStart = "${datamile-cmd}/bin/datamile interface";
          Restart = "on-failure";
          RestartSec = 5;
        };
      };

      hm.file.".config/datamile" = dotfiles.link ".config/datamile/new";
    };
}
