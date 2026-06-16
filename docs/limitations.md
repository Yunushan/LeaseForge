# Limitations

LeaseForge is a starter project, not a commercial DDI product.

## Kea HA topology

The default 3-node topology is **primary + standby + backup**. It is not a three-active-node quorum cluster. The backup server receives lease updates for recovery but does not automatically replace both active peers without administrator action.

## Kubernetes

Kubernetes DHCP deployments need host networking, strict pod placement, and DHCP relay. Treat the included manifests as a production starting point that must be adapted to your network.

## Windows

Kea raw service installation is not supported on Windows. Use Docker/WSL2/remote Linux/FreeBSD for Kea, or the OpenDHCPServer provider profile if you need a Windows-native open-source DHCP server.

## macOS

macOS can render configs and may build/run Kea for testing, but it is not recommended as a premium enterprise DHCP server OS.
