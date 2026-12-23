{ ... }:

{
  networking = {
    hostName = "blr";
    networkmanager.enable = true;
    firewall.enable = true;
    firewall.allowedTCPPorts = [ 6666 ];

    # The iptables firewall is 70 separate iptables calls, which costs 22 s of
    # cold page cache on this disk. The nftables backend loads one ruleset.
    nftables.enable = true;
  };
}
