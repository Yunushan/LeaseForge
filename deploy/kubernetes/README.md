# Kubernetes / k3s / RKE2 deployment

These manifests are compatible with standard Kubernetes, k3s, and RKE2. They are **not** a generic “run DHCP anywhere” solution. DHCP is network-sensitive.

## Requirements

- Three worker nodes or three explicitly selected nodes.
- Stable node IP addresses.
- `hostNetwork: true`.
- `NET_RAW` and `NET_BIND_SERVICE` capabilities.
- DHCP relay / IP-helper on routers/firewalls/core switches pointing to the node IPs.
- Pod anti-affinity so only one DHCP pod runs on a node.
- Firewall restrictions for TCP/8004 and TCP/8005.

## Install

Edit `deploy/kubernetes/base/configmap.yaml` first and replace all `192.0.2.x` examples.

```bash
kubectl apply -k deploy/kubernetes/base
kubectl -n leaseforge-system get pods -o wide
```

## k3s

```bash
kubectl apply -k deploy/kubernetes/base
```

## RKE2

```bash
kubectl apply -k deploy/kubernetes/base
```

## Production warning

For premium enterprise DHCP, raw dedicated servers/VMs are simpler and safer. Use Kubernetes only when your networking team has validated relay paths, host firewall policy, pod placement, upgrades, and failure scenarios.
