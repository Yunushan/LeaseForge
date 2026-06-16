# Operating-system support

LeaseForge has two kinds of support:

1. **Control/render support**: the CLI can render configs on any host with Python 3.
2. **Raw service installation support**: the installer installs DHCP packages and services on the node itself.

## Matrix

| Platform | Render/control | Raw Kea | Docker | Kubernetes/k3s/RKE2 | Notes |
|---|---:|---:|---:|---:|---|
| Ubuntu Server | yes | yes | yes | yes | Recommended Linux path. |
| Debian | yes | yes | yes | yes | Recommended Linux path. |
| Linux Mint | yes | best-effort | yes | yes | Treated as Ubuntu/Debian family. |
| RHEL | yes | yes | yes | yes | Recommended RPM path. |
| AlmaLinux | yes | best-effort | yes | yes | RHEL-compatible. |
| Rocky Linux | yes | best-effort | yes | yes | RHEL-compatible. |
| Oracle Linux | yes | best-effort | yes | yes | RHEL-compatible. |
| openSUSE | yes | best-effort | yes | yes | Uses distro packages. |
| Manjaro / Arch | yes | best-effort | yes | yes | Uses package availability. |
| FreeBSD | yes | yes | yes | via cluster | Good BSD option. |
| OpenBSD / NetBSD | yes | best-effort | yes | via cluster | Package availability varies. |
| macOS | yes | build/testing only | yes | control only | Not recommended as production DHCP node. |
| Windows / Windows Server | yes | no for Kea | yes | control only | Use Docker/WSL2/remote Linux/FreeBSD for Kea, or OpenDHCPServer profile. |

## Notes

- Kea raw production nodes should be Linux or FreeBSD where possible.
- Windows can host the repository, render configs, and run Docker-based test deployments, but Kea raw service deployment is not supported.
- macOS should be used for rendering, testing, and control, not as a central production DHCP server.
