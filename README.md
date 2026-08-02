<div align="center">
  <h1>LeaseForge GitOps Workspace</h1>

  <p><strong>Zero-subscription, enterprise-style DHCP CI/CD and GitOps workspace for 3-node ISC Kea HA deployments.</strong></p>

  <p>
    <a href="https://github.com/Yunushan/LeaseForge/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/Yunushan/LeaseForge/actions/workflows/ci.yml/badge.svg"></a>
    <img alt="build ready" src="https://img.shields.io/badge/build-ready-brightgreen">
    <img alt="release v0.1.0" src="https://img.shields.io/badge/release-v0.1.0-blue">
    <img alt="license 0BSD" src="https://img.shields.io/badge/license-0BSD-blue">
    <img alt="default Kea 3-node HA" src="https://img.shields.io/badge/default-Kea%203--node%20HA-orange">
    <img alt="actions runtime Node.js 24 LTS" src="https://img.shields.io/badge/actions%20runtime-Node.js%2024%20LTS-brightgreen">
    <img alt="deploy raw Docker Kubernetes" src="https://img.shields.io/badge/deploy-raw%20%7C%20Docker%20%7C%20Kubernetes-purple">
    <img alt="providers Kea dnsmasq ISC DHCP" src="https://img.shields.io/badge/providers-Kea%20%7C%20dnsmasq%20%7C%20ISC%20DHCP-blue">
    <img alt="provider goal 30 free open-source DHCP servers" src="https://img.shields.io/badge/provider%20goal-30%20free%20open--source%20DHCP%20servers-blueviolet">
    <img alt="OS support goal 100 percent matrix coverage" src="https://img.shields.io/badge/OS%20support%20goal-100%25%20matrix%20coverage-brightgreen">
    <img alt="secrets not included" src="https://img.shields.io/badge/secrets-not%20included-brightgreen">
  </p>

  <p>
    <a href="#quick-start-render-the-default-3-node-kea-ha-configs">Quick Start</a> &bull;
    <a href="docs/architecture.md">Architecture</a> &bull;
    <a href="#support-goals">Support Goals</a> &bull;
    <a href="#raw-installation-on-three-servers">Raw Install</a> &bull;
    <a href="#docker-installation">Docker</a> &bull;
    <a href="#kubernetes--k3s--rke2-installation">Kubernetes</a> &bull;
    <a href="docs/production-hardening.md">Production Hardening</a> &bull;
    <a href="#supported-dhcp-providers">Providers</a> &bull;
    <a href="#license">License</a>
  </p>
</div>

---

**LeaseForge** is a 0BSD-licensed, forge-ready starter project for installing and operating open-source DHCP servers. Its default target is a **3-node ISC Kea DHCP HA topology**:

```text
kea1 = primary active DHCP server
kea2 = standby automatic failover peer
kea3 = backup lease-replication peer for recovery / manual promotion
```

The project is ready to publish on **GitHub, GitLab, Bitbucket, or Gitea**. It includes CI templates, issue templates, Docker/Kubernetes assets, raw host installers, Ansible examples, documentation, and a small dependency-free Python CLI for rendering configurations.

> Recommended repository name: **LeaseForge**  
> Recommended slug: `leaseforge`

## Why this topology?

Kea HA is intentionally not a classic three-active-node DHCP cluster. The safe default in this project is **primary + standby + backup**. The active pair can fail over automatically; the backup receives lease updates and is intended for fast recovery/manual promotion.

For premium / enterprise deployments, prefer **raw installation on three dedicated Linux or FreeBSD servers/VMs** with DHCP relay / IP helper configured on your routers, firewalls, or core switches.

## Support goals

LeaseForge's long-term goal is **real 100% support** for the target DHCP providers and operating systems, meaning tested, documented, reproducible support rather than a shallow compatibility list.

| Goal | Target | Completion rule |
|---|---:|---|
| Free/open-source DHCP servers | 30 providers | Every provider must pass the provider support gate below before it counts as supported. |
| Operating systems | 100% matrix coverage | Every OS family in the support matrix must pass the OS support gate below before it counts as supported. |
| Current baseline | 5 provider profiles | Kea is the production profile today; additional providers are staged as lightweight, legacy, Windows/Linux fallback, or advanced policy profiles. |

A DHCP provider is not considered **100% supported** until LeaseForge has all of the following for it:

1. Provider metadata in `config/providers/<provider>/provider.json`.
2. Config rendering or adapter logic for the provider's real configuration format.
3. At least one validation fixture or example config.
4. Automated validation in CI or a documented reason the provider cannot be validated offline.
5. Install/run documentation for raw host, container, or delegated remote deployment.
6. Clear notes for HA capability, IPv4/IPv6 support, lease persistence, security boundaries, and known limitations.

An operating system is not considered **100% supported** until LeaseForge has all of the following for it:

1. A documented render/control path from that OS.
2. A documented raw, container, WSL2, remote-target, or Kubernetes path for running DHCP safely.
3. Install prerequisites and package/source notes for every DHCP provider that can run natively there.
4. Validation commands that are tested or clearly marked as best-effort when upstream packages are unavailable.
5. CI, manual verification notes, or release checklist evidence for the supported path.
6. Clear limitations when the OS can control/render configs but should not run the DHCP server in production.

The OS completion goal covers the explicit support matrix below: Ubuntu Server, Debian, Linux Mint, RHEL, AlmaLinux, Rocky Linux, Oracle Linux, openSUSE, Manjaro/Arch, FreeBSD, OpenBSD, NetBSD, macOS, Windows, and Windows Server. When an upstream DHCP server cannot run natively on an OS, LeaseForge will still document the supported alternative path such as Docker, WSL2, remote Linux/BSD targets, or Kubernetes with host networking.

The detailed 30-provider target comparison, OS completion matrix, and verification checklist are tracked in [`docs/support-goals.md`](docs/support-goals.md).

## Supported DHCP providers

| Provider | Status | Default | Notes |
|---|---:|---:|---|
| `kea` | production profile | yes | ISC Kea DHCPv4 with HA config rendering. DHCPv6 template hooks are included for extension. |
| `dnsmasq` | lightweight profile | no | Good for branch/lab/router use, not central enterprise HA. |
| `isc-dhcp` | legacy profile | no | Included for migration/compatibility only. New deployments should use Kea. |
| `opendhcpserver` | Windows/Linux fallback profile | no | Useful when a Windows-native open-source DHCP server is required. |
| `freeradius-dhcp` | advanced policy profile | no | Skeleton for ISP/AAA-heavy designs. |

## Supported installation methods

| Method | Command / assets | Best use |
|---|---|---|
| `raw` | `scripts/install_raw.sh` | Recommended enterprise deployment on dedicated servers/VMs. |
| `docker` | `deploy/docker/compose.node.yml` | One container per physical/VM node with host networking. |
| `kubernetes` | `deploy/kubernetes/base` | Advanced; requires host networking and careful node placement. |
| `k3s` | same Kubernetes manifests | Edge clusters with DHCP relay. |
| `rke2` | same Kubernetes manifests | Enterprise Kubernetes/Rancher environments. |

## Supported operating systems

LeaseForge supports rendering and orchestration from Linux, Windows, Windows Server, macOS, and BSD hosts. Raw Kea service installation is best on the platforms where Kea packages or ports are available.

| OS family | Raw Kea install | Docker/K8s control | Notes |
|---|---:|---:|---|
| Ubuntu Server | yes | yes | Use ISC Cloudsmith packages or distro packages. |
| Debian | yes | yes | Use ISC Cloudsmith packages or distro packages. |
| Linux Mint | best-effort | yes | Treated as Ubuntu/Debian family. |
| RHEL | yes | yes | Use ISC Cloudsmith RPM packages. |
| AlmaLinux | best-effort | yes | RHEL-compatible path. |
| Rocky Linux | best-effort | yes | RHEL-compatible path. |
| Oracle Linux | best-effort | yes | RHEL-compatible path. |
| openSUSE | best-effort | yes | Uses distro packages if available. |
| Manjaro / Arch | best-effort | yes | Uses `pacman` package if available. |
| FreeBSD | yes | yes | Uses FreeBSD package/port path. |
| OpenBSD / NetBSD | best-effort | yes | Package availability varies. |
| macOS | render/build-control only | yes | Kea is best-effort build/run; not recommended as production DHCP server. |
| Windows / Windows Server | no for Kea raw | yes | Kea does not have a Windows port. Use Docker/WSL2/remote Linux/FreeBSD, or `opendhcpserver` profile. |

## Quick start: render the default 3-node Kea HA configs

```bash
git clone https://example.com/your-org/leaseforge.git
cd leaseforge

python3 bin/leaseforge init-config --out leaseforge.json
python3 bin/leaseforge render --config leaseforge.json --out rendered --server all
```

Generated files:

```text
rendered/
├── kea1/kea-dhcp4.conf
├── kea2/kea-dhcp4.conf
└── kea3/kea-dhcp4.conf
```

Edit `leaseforge.json` before production use. Replace the example IPs, interface names, subnet, pool, DNS, and router options.

## Raw installation on three servers

Run this on each server after rendering or copying the correct node config:

```bash
# kea1
sudo scripts/install_raw.sh --dhcp-server kea --node-name kea1 --config-dir rendered/kea1 --use-isc-repo

# kea2
sudo scripts/install_raw.sh --dhcp-server kea --node-name kea2 --config-dir rendered/kea2 --use-isc-repo

# kea3
sudo scripts/install_raw.sh --dhcp-server kea --node-name kea3 --config-dir rendered/kea3 --use-isc-repo
```

Use `--dry-run` first in a production environment:

```bash
sudo scripts/install_raw.sh --dhcp-server kea --node-name kea1 --config-dir rendered/kea1 --use-isc-repo --dry-run
```

## Docker installation

Run one node per host. Do not run all three DHCP containers on the same host network because DHCPv4 uses UDP/67.

```bash
python3 bin/leaseforge render --config leaseforge.json --out rendered --server all

LEASEFORGE_NODE=kea1 LEASEFORGE_CONFIG_DIR="$PWD/rendered/kea1" docker compose -f deploy/docker/compose.node.yml up -d
```

Repeat on the other two hosts with `kea2` and `kea3`.

## Kubernetes / k3s / RKE2 installation

The included manifests are a starting point, not a blind production default. DHCP in Kubernetes requires host networking, `NET_RAW`, predictable node placement, and usually DHCP relay/IP-helper pointed at the node IPs.

```bash
kubectl apply -k deploy/kubernetes/base
```

Before applying, replace the example addresses in the ConfigMap with your real node/server IPs.

## CLI examples

```bash
python3 bin/leaseforge doctor --method raw --dhcp-server kea
python3 bin/leaseforge render --config examples/kea-ha3.json --out rendered --server all
python3 bin/leaseforge render --config examples/kea-ha3.json --out rendered --server kea1
python3 bin/leaseforge print-install --method raw --dhcp-server kea --node-name kea1
```

## Production recommendations

1. Use three dedicated VMs/servers with static IP addresses.
2. Start with Kea DHCPv4 in hot-standby HA plus a backup peer.
3. Use DHCP relay/IP helper on L3 gateways instead of putting DHCP servers directly in every VLAN.
4. Restrict Kea API/HA ports with host firewalls.
5. Put rendered configs in Git and protect changes with pull requests.
6. Monitor `status-get`, `ha-heartbeat`, service health, lease utilization, and logs.

See `docs/production-hardening.md` for a checklist.

## Repository layout

```text
bin/leaseforge                   # dependency-free Python CLI
config/                          # sample cluster specs and provider metadata
scripts/                         # raw/Docker install helpers and health checks
deploy/docker/                   # Docker Compose per-node deployment
deploy/kubernetes/base/          # Kustomize base for Kubernetes/k3s/RKE2
ansible/                         # optional raw-host automation examples
docs/                            # architecture, OS support, production hardening
.github/, .gitea/, .gitlab-ci.yml, bitbucket-pipelines.yml
```

## License

0BSD. See `LICENSE`.
