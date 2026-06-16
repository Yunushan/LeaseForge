# Enterprise quick recommendation

Use **ISC Kea** with LeaseForge's raw deployment path:

```text
3 servers or VMs
kea1 = primary
kea2 = standby
kea3 = backup
DHCP relay/IP-helper points to kea1 and kea2
```

Avoid central DHCP in Kubernetes unless the network team explicitly signs off on host networking, relay paths, and failure testing.
