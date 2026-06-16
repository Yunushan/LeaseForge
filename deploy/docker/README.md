# Docker deployment

Run **one LeaseForge node per host** when using `network_mode: host`, because DHCPv4 binds UDP/67 and Kea HA uses node-specific API/HA listeners.

```bash
python3 bin/leaseforge render --config examples/kea-ha3.json --out rendered --server all

LEASEFORGE_NODE=kea1 LEASEFORGE_CONFIG_DIR="$PWD/rendered/kea1" docker compose -f deploy/docker/compose.node.yml up -d
```

Repeat on host 2 and host 3 with `kea2` and `kea3`.

## Production notes

- Use static node IP addresses.
- Use a dedicated management/HA network where possible.
- Restrict TCP/8004 and TCP/8005 with host firewall rules.
- Use DHCP relay/IP helper on L3 gateways for VLANs not directly connected to the DHCP node.
- Do not expose the Kea management API to untrusted networks.
