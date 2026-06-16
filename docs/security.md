# Security policy for deployments

DHCP infrastructure is security-sensitive. Treat all generated configs as infrastructure code.

## Minimum controls

- Restrict Kea API and HA ports to trusted management networks.
- Use private IPs for HA peer URLs.
- Keep package repositories trusted and pinned where possible.
- Review config diffs before applying.
- Keep backups of prior configs and leases.
- Disable or remove unused DHCP providers.

## Reporting vulnerabilities in this project

Open a private security advisory on your forge, or email the maintainers listed in your fork. Do not publish exploitable details before a fix is available.
