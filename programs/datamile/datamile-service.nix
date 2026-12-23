{ ... }:

{
  flake.nixosModules.datamile-service = { id, ... }: {
    # The units need the session display variables. Starting after the
    # graphical session target gives them DISPLAY and WAYLAND_DISPLAY.
    hm.systemd.user.services = {
      datamile-server = {
        Unit = {
          Description = "Datamile backend server";
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Service = {
          Type = "simple";
          WorkingDirectory = "/home/${id.user}";
          ExecStart = "/run/current-system/sw/bin/datamile server";
          Restart = "on-failure";
          RestartSec = "5s";
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };

      datamile-interface = {
        Unit = {
          Description = "Datamile web interface";
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" "datamile-server.service" ];
        };
        Service = {
          Type = "simple";
          WorkingDirectory = "/home/${id.user}";
          ExecStart = "/run/current-system/sw/bin/datamile interface";
          Restart = "on-failure";
          RestartSec = "5s";
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
  };
}
