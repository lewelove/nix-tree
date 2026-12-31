#!/usr/bin/env nix-shell
#! nix-shell -i bash -p v2raya xray nftables

# Log the script's own output as well; v2rayA's daemon output goes to /root/v2raya.log below.
exec > >(tee -a /root/v2raya-start.log) 2>&1

# --- firewall: allow tcp/2017 from LAN (idempotent) ---
command -v nft >/dev/null || echo "WARN: nft not found — re-enter with: nix-shell -p v2raya xray nftables"
nft list chain ip filter nixos-fw 2>/dev/null | grep -q "dport 2017" || nft insert rule ip filter nixos-fw tcp dport 2017 counter accept
nft list chain ip6 filter nixos-fw 2>/dev/null | grep -q "dport 2017" || nft insert rule ip6 filter nixos-fw tcp dport 2017 counter accept

# --- shim: make v2rayA see xray as its "v2ray" core ---
mkdir -p /run/v2raya-core
ln -sfn "$(readlink -f "$(command -v xray)")" /run/v2raya-core/v2ray
readlink /run/v2raya-core/v2ray      # should show ...-xray-.../bin/xray

# --- stop any old instance ---
pkill -x v2rayA 2>/dev/null
pkill -x v2ray 2>/dev/null
sleep 1

# --- start detached (survives exiting nix-shell/SSH) ---
PATH="/run/v2raya-core:$PATH" setsid -f v2rayA --address 0.0.0.0:2017 >/root/v2raya.log 2>&1
