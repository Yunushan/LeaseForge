# Architecture

LeaseForge is an installer/orchestration starter for open-source DHCP servers.

## Default Kea topology

```text
                 DHCP relay / IP helper
                         │
       ┌─────────────────┼─────────────────┐
       │                 │                 │
 ┌─────▼─────┐     ┌─────▼─────┐     ┌─────▼─────┐
 │   kea1    │     │   kea2    │     │   kea3    │
 │ primary   │◄───►│ standby   │────►│ backup    │
 │ active    │     │ failover  │     │ lease copy │
 └───────────┘     └───────────┘     └───────────┘
```

- `kea1` answers clients during normal operation.
- `kea2` receives lease updates and takes over automatically when failover conditions are met.
- `kea3` receives lease updates as a backup peer and is intended for recovery/manual promotion.

## Network ports

| Purpose | Default | Notes |
|---|---:|---|
| DHCPv4 server | UDP/67 | Requires raw sockets or relayed UDP depending on design. |
| Kea direct management API | TCP/8004 | Bind to private management IP or loopback. Restrict by firewall. |
| Kea HA listener | TCP/8005 | Dedicated HA listener; do not expose publicly. |

## Recommended production pattern

- Three static DHCP nodes on a management/server VLAN.
- DHCP relay/IP-helper on each client VLAN gateway.
- Private firewall policy allowing only relay traffic and HA/API traffic between nodes.
- GitOps-style config review before deployment.
- Health monitoring for Kea services and HA status.

## Why not default Kubernetes?

Kubernetes can run Kea, but DHCP is tied to L2/L3 behavior, relay paths, raw sockets, and host networking. Raw VMs/servers are easier to debug and safer for enterprise DHCP.
