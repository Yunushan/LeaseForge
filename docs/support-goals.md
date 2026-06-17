# Support goals and verification matrix

LeaseForge's support goal is to reach **real 100% support** for the target DHCP server/provider list and the target operating-system matrix. In this project, 100% support means tested, documented, reproducible support with clear limitations. It does not mean a name appears in a compatibility list.

Current status is intentionally separate from the goal. Kea is the production profile today. Other providers and OS paths must pass the gates below before they can be called fully supported.

## Provider support gate

A DHCP server/provider counts as 100% supported only when all of these are complete:

1. Provider metadata exists in `config/providers/<provider>/provider.json`.
2. LeaseForge can render native configuration, generate adapter output, or produce a documented automation handoff for that provider.
3. At least one example fixture exists for the provider.
4. Unit tests cover render or adapter behavior.
5. CI runs validation for the provider, or the docs explain why offline validation is not possible.
6. Install/run documentation exists for every supported path: raw host, container, Kubernetes, remote target, or platform-native package.
7. OS compatibility notes exist for the target OS matrix.
8. HA/failover, IPv4, IPv6, lease persistence, API/DB automation, security boundaries, and known limitations are documented.
9. The provider has a release checklist entry proving the verification commands passed.

## OS support gate

An operating system counts as 100% supported only when all of these are complete:

1. Render/control usage is documented from that OS.
2. Native install, container, WSL2, remote-target, or Kubernetes operation is documented where technically possible.
3. Package, source-build, or upstream availability notes exist for each provider that can run on the OS.
4. Validation commands are documented and tested, or marked best-effort with a clear reason.
5. Security notes cover privileges, network interfaces, host networking, firewall ports, and lease storage.
6. Unsupported native runtime cases are explicit, with a supported alternative path.
7. CI evidence, manual verification notes, or a release checklist exists for the OS path.

## Required verification commands

Every support-expansion change should keep these checks green:

```bash
python3 bin/leaseforge verify-support
python3 bin/leaseforge support-matrix
python3 bin/leaseforge validate --config examples/kea-ha3.json
python3 bin/leaseforge render --config examples/kea-ha3.json --out /tmp/leaseforge-render-test --server all
python3 -m unittest discover -s tests -v
```

The unit suite renders every provider ID in `config/support/providers.json`. Providers without a native renderer produce a tested `leaseforge-provider-adapter.json` handoff until native support is implemented.

Provider-specific work should add equivalent validation commands for the provider being added. Documentation-only changes should still pass markdown whitespace checks and should not claim completed support without evidence.

Use strict completion mode only when preparing a release that is intended to claim full support:

```bash
python3 bin/leaseforge verify-support --strict-complete
```

That command is expected to fail until all 30 providers and all 15 OS targets pass every support gate.

## Target OS completion matrix

| OS family | Target support path | Completion evidence required |
|---|---|---|
| Ubuntu Server | Raw Kea/provider packages, Docker, Kubernetes control | Package notes, raw install docs, render/control validation, CI or release checklist. |
| Debian | Raw Kea/provider packages, Docker, Kubernetes control | Package notes, raw install docs, render/control validation, CI or release checklist. |
| Linux Mint | Ubuntu/Debian-family render/control, best-effort raw where packages work | Compatibility notes, prerequisites, render/control validation, limitations. |
| RHEL | Raw provider packages, Docker, Kubernetes control | RPM/package notes, firewall/service docs, render/control validation, CI or release checklist. |
| AlmaLinux | RHEL-compatible path | Compatibility notes, prerequisites, render/control validation, limitations. |
| Rocky Linux | RHEL-compatible path | Compatibility notes, prerequisites, render/control validation, limitations. |
| Oracle Linux | RHEL-compatible path | Compatibility notes, prerequisites, render/control validation, limitations. |
| openSUSE | Distro packages where available, Docker, Kubernetes control | Package/source notes, service docs, render/control validation, limitations. |
| Manjaro / Arch | Arch-family packages where available, Docker control | Package/source notes, service docs, render/control validation, limitations. |
| FreeBSD | Ports/packages where available, raw service path | Port/package notes, service docs, render/control validation, limitations. |
| OpenBSD | Native/provider-specific daemon paths where available | Package/base-system notes, service docs, render/control validation, limitations. |
| NetBSD | Package/source paths where available | Package/source notes, service docs, render/control validation, limitations. |
| macOS | Render/build-control only, remote Linux/BSD target recommended | Render/control docs, remote-target docs, explicit production-runtime limitation. |
| Windows | Render/control, WSL2, Docker Desktop, remote Linux/BSD target, Windows-native providers where available | PowerShell usage notes, WSL2/Docker/remote docs, Windows-native provider docs, limitations. |
| Windows Server | Render/control, WSL2 or remote Linux/BSD target, Windows-native providers where available | Server firewall/service notes, remote/Windows-native provider docs, limitations. |

## 30 open-source DHCP server/provider target comparison

This table is the target provider roadmap. Rows marked "target" are not complete support claims. `netbootd` is kept as provider slot 30 but must be researched and verified upstream before implementation.

| # | DHCP server/provider | IPv4 | IPv6 | HA/failover | API/DB/automation | Best use case | Enterprise score | LeaseForge status |
|---:|---|---|---|---|---|---|---:|---|
| 1 | ISC Kea DHCP | yes | yes | Strong HA hooks, load-balancing, hot-standby | REST API support, MySQL/PostgreSQL, DDNS, hooks, NETCONF/YANG | Enterprise, ISP, datacenter DHCP | 5/5 | production baseline |
| 2 | FreeRADIUS DHCP | yes | yes in newer v4 protocol model | Architecture-dependent HA around SQL/policy backend | Policy engine, SQL, LDAP, REST, unlang, AAA integration | ISP subscriber DHCP, Option 82, policy-heavy networks | 4.5/5 | profile scaffold |
| 3 | Jagornet DHCP Server | yes | yes | Primary/backup HA using gRPC | REST API, DDNS, static bindings, client classes, Java, Docker/OCI | Java shops, API-driven DHCP, Kea alternative | 4/5 | target |
| 4 | dnsmasq | yes | yes | Limited, usually external HA/VRRP only | Simple config, DNS, DHCP, TFTP, PXE, RA | SMB, branch, router, lab, PXE helper | 3.5/5 | profile scaffold |
| 5 | Open DHCP Server | yes | limited | Replicated fail-safe mode | Web lease status, relay agent, BOOTP, PXE, filtering | Windows/Linux SMB, simple multi-subnet DHCP | 3.5/5 | profile scaffold |
| 6 | OpenWrt odhcpd | yes | yes | Limited, router/platform HA only | OpenWrt UCI integration, RA, DHCPv6, prefix delegation, relay | OpenWrt routers, IPv6 home/branch router DHCP | 3/5 | target |
| 7 | ISC DHCP / isc-dhcp-server | yes | yes | Legacy failover | OMAPI, DDNS, classing, old architecture | Existing legacy environments only | 2.5/5 | profile scaffold |
| 8 | OpenBSD dhcpd | yes | no for this daemon | Basic sync options, not modern enterprise HA | Flat-file config, lease file | OpenBSD firewall/router/simple LAN | 2.5/5 | target |
| 9 | BusyBox udhcpd | yes | no | no | Minimal config, tiny footprint | Embedded Linux, appliances, rescue images | 2/5 | target |
| 10 | systemd-networkd DHCPServer | yes | no, mainly DHCPv4 server | no | Native systemd-networkd `.network` config | VM bridges, containers, tiny internal networks | 2/5 | target |
| 11 | dhcpy6d | no | yes | limited | MySQL/PostgreSQL/SQLite, BIND DDNS, MAC/DUID/hostname matching | DHCPv6-only networks wanting MAC-like control | 3/5 | target |
| 12 | WIDE-DHCPv6 / dhcp6s | no | yes | limited | Traditional config | Legacy DHCPv6 and BSD/Linux DHCPv6 testing | 2/5 | target |
| 13 | Dibbler | no | yes | limited | DHCPv6 server/client/relay | Historical DHCPv6 labs | 1/5 | target |
| 14 | CoreDHCP | yes | yes | not mature enterprise HA | Plugin architecture, Go, modular | Developers, labs, custom DHCP plugins | 2.5/5 | target |
| 15 | Dora | yes | planned/eventual DHCPv6 | not mature HA | Rust, SQLite, metrics, lease HTTP API, DDNS, client classes | Modern DHCPv4 experimentation | 2.5/5 | target |
| 16 | staticDHCPd | yes | no | external only | Python, customizable static/custom mapping | Custom static DHCP workflows, labs, controlled networks | 2.5/5 | target |
| 17 | Simple DHCP Server | yes | no | no | Python GUI, client list, CSV-style simplicity | Lab, education, small test LAN | 1.5/5 | target |
| 18 | minidhcp | yes | no | no | Command-line single-host assignment | Bringing one device online, recovery, lab | 1.5/5 | target |
| 19 | Charrua / charrua-unix | yes | no | no | OCaml/MirageOS, stripped ISC-style config | MirageOS, OCaml, unikernel research | 2/5 | target |
| 20 | Google MicroDHCPd | yes | no | app-specific | gRPC, VMRegistry-based | Internal VM registry and gRPC lab use | 1.5/5 | target |
| 21 | rdhcpd | yes | yes | Claimed active-active/Raft HA | Rust, single binary, no external DB claim | New project, requires heavy testing | 2.5/5 | target |
| 22 | RustyDHCP | yes | no | no | Rust, zero dependencies, simple lease file | Learning, tiny lab DHCP | 1.5/5 | target |
| 23 | dhcpr | yes | claimed | no or unclear | Rust project, small repo | Experimental Rust DHCP | 1/5 | target |
| 24 | dhcpsd | yes | no | no | Plugin-driven configuration, lease file plugin | Simple C/BSD-style plugin DHCP experiments | 2/5 | target |
| 25 | RDK DHCPManager | yes | yes | platform-dependent | RDK-B gateway integration, lease events | Broadband gateway firmware and embedded appliance | 2/5 | target |
| 26 | jpmikkers DHCPServer | yes | no | no | C#/.NET library/server, DHCP options, netbooting | Embedded .NET apps, PLC/blade rack provisioning | 2/5 | target |
| 27 | crossbowerbt/dhcpserver | yes | no | no | Pure C, no dependencies, beta | Learning and small custom C DHCP | 1/5 | target |
| 28 | blind-oracle/go-dhcpd | yes | no | no | Go, dynamic subnet generation | Specific custom project or lab | 1.5/5 | target |
| 29 | jrgp/golang-dhcpd | yes | no | no | Tiny Go DHCP server, Linux-only | Learning DHCP wire protocol | 1/5 | target |
| 30 | netbootd | needs verification | needs verification | needs verification | needs verification | Netboot/PXE-oriented candidate; upstream scope must be verified | needs verification | candidate needs upstream verification |

## Completion checklist for each new provider

Use this checklist when moving a provider from target to supported:

```text
[ ] Confirm upstream license is free/open-source.
[ ] Confirm upstream is a DHCP server/provider, not only a client, relay, or library.
[ ] Add provider metadata under config/providers/.
[ ] Add render or adapter behavior.
[ ] Add at least one example fixture.
[ ] Add unit tests.
[ ] Add provider-specific validation where possible.
[ ] Add OS compatibility notes.
[ ] Add install/run docs.
[ ] Add security and limitation notes.
[ ] Update README support table only after checks pass.
```
