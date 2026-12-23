{ ... }:

{
  flake.nixosModules.paseo = { pkgs, id, ... }: {
    systemd.services.paseo = {
      description = "Paseo daemon";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];

      # No package PATH here. A login shell reads /etc/profile, which gives
      # the daemon the same PATH as a terminal session. That PATH has the
      # NixOS profiles and wrappers, so pi and the speech worker can run
      # tools such as tar and the user's own CLIs.
      enableDefaultPath = false;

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
        ExecStart = "${pkgs.bash}/bin/bash -lc 'exec ${pkgs.paseo}/bin/paseo-server'";
        Restart = "on-failure";
        RestartSec = 5;
        KillSignal = "SIGTERM";
        TimeoutStopSec = 15;
      };
    };

    networking.firewall.allowedTCPPorts = [ 6767 ];
  };
}
