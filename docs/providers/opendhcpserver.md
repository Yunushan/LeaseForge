# OpenDHCPServer provider

The `opendhcpserver` profile exists for Windows/Linux environments where a Windows-native open-source DHCP server is required.

Use this profile only after reviewing upstream documentation, security posture, and HA behavior. For premium enterprise DHCP, LeaseForge still recommends ISC Kea on Linux/FreeBSD.

Suggested use cases:

- Temporary Windows-native lab DHCP.
- Migration bridge where Linux/FreeBSD Kea nodes are not yet available.
- Small isolated networks.

Not recommended for:

- Large central enterprise DHCP.
- Environments requiring modern Kea-style API automation and HA semantics.
