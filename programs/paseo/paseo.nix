{ ... }:

{
  flake.nixosModules.paseo = { pkgs, id, ... }: {
    systemd.services.paseo = {
      description = "Paseo daemon";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];

      # The daemon runs pi and the commands pi uses.
      path = with pkgs; [ bash git pi-coding-agent procps ];

      environment = {
        PASEO_HOME = "/home/${id.user}/.paseo";
        PASEO_LISTEN = "0.0.0.0:6767";
        PASEO_WEB_UI_ENABLED = "true";
        PASEO_RELAY_ENABLED = "false";
      };

      serviceConfig = {
        Type = "simple";
        User = id.user;
        Group = "users";
        ExecStart = "${pkgs.paseo}/bin/paseo-server";
        Restart = "on-failure";
        RestartSec = 5;
        KillSignal = "SIGTERM";
        TimeoutStopSec = 15;
      };
    };

    networking.firewall.allowedTCPPorts = [ 6767 ];
  };
}
