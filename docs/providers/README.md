# Provider support levels

LeaseForge tracks 30 DHCP server/provider targets, but not every target has the same support level yet.

## Native renderer

A native renderer writes the provider's actual configuration format. These providers currently have native render output:

| Provider | Output |
|---|---|
| `kea` | `kea-dhcp4.conf` |
| `dnsmasq` | `dnsmasq.conf` |
| `isc-dhcp` | `dhcpd.conf` |
| `opendhcpserver` | `OpenDHCPServer.ini` |
| `openbsd-dhcpd` | `dhcpd.conf` |
| `busybox-udhcpd` | `udhcpd.conf` |
| `systemd-networkd-dhcpserver` | `<interface>.network` |

Native render output is still not the same as full production support. The provider must also pass metadata, docs, OS notes, limitations, and release-evidence gates before LeaseForge calls it 100% supported.

## Adapter handoff

All other target providers render `leaseforge-provider-adapter.json`. This is a tested normalized DHCP model containing the selected node, DHCPv4/DHCPv6 settings, and provider identity. It is useful for building provider-specific integrations without losing the LeaseForge input model.

Adapter output is **not** a native upstream config file. It satisfies the render/adapter gate, but it does not complete the provider support gate by itself.

## Verification

Run:

```bash
python3 bin/leaseforge verify-support
python3 bin/leaseforge support-matrix
python3 -m unittest discover -s tests -v
```

Run strict mode only for a release that claims full support:

```bash
python3 bin/leaseforge verify-support --strict-complete
```

