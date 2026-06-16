# DHCP relay / IP-helper notes

Most enterprise deployments should centralize DHCP servers and use DHCP relay on the Layer 3 gateway of each client VLAN.

## Generic workflow

1. Put Kea nodes on a server/management network.
2. Configure each client VLAN gateway to relay DHCP to all active DHCP node IPs.
3. Ensure return routes and firewall rules allow DHCP traffic.
4. Test one VLAN at a time.

## Relay target list

For the default topology, point relay/IP-helper to the active pair first:

```text
kea1 primary: 192.0.2.11
kea2 standby: 192.0.2.12
```

The backup node `kea3` receives lease updates but is not automatically active. Do not add it to relay targets unless you intentionally promote it.

## Important

Do not run two unrelated DHCP services for the same scope. Duplicate authoritative DHCP servers can break client addressing.
