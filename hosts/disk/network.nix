{ ... }:

{
  networking = {
    hostName = "disk";
    networkmanager.enable = true;
    nameservers = [ "1.1.1.1" ];

    firewall = {
      checkReversePath = "loose";
      allowedTCPPorts = [ 80 8080 2234 2235 ];
      allowedUDPPorts = [ 9 2234 2235 ];
    };
  };
}
