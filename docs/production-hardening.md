# Production hardening checklist

## Before enabling DHCP relay

- Replace all documentation addresses (`192.0.2.0/24`) with real addressing.
- Confirm node IPs are static and reachable between Kea peers.
- Confirm `interface` names are correct on every node.
- Validate JSON using `python3 -m json.tool` or `kea-dhcp4 -t` where available.
- Ensure no old DHCP server is still authoritative for the same VLANs.

## API and HA security

- Bind management API only to a private management interface or loopback.
- Restrict TCP/8004 and TCP/8005 with host firewalls.
- Keep HA listener dedicated to HA commands.
- Prefer HTTPS/mTLS or an authenticated reverse proxy for management API access.
- Do not expose Kea API to client VLANs.

## System hardening

- Run on hardened Linux/FreeBSD images.
- Keep Kea packages updated.
- Enable NTP/time sync.
- Send logs to SIEM/syslog.
- Back up `/etc/kea`, rendered LeaseForge specs, and lease databases.
- Use infrastructure-as-code and pull requests for config changes.

## Network design

- Use DHCP relay/IP-helper on routers, firewalls, or L3 switches.
- Avoid running DHCP servers directly on many client VLANs.
- Test failover with real DHCP clients and relay paths.
- Document rollback: disable relay to new nodes, re-enable old DHCP only if leases/subnets are compatible.

## Monitoring ideas

- `status-get` via Kea API.
- HA heartbeat and HA state commands.
- Lease utilization by subnet.
- Process health via systemd or container health checks.
- Log alerts for packet drops, config errors, failed HA sync, and exhausted pools.
