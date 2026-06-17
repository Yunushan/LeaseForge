# Kea provider release evidence

Date: 2026-06-17

Provider: `kea`

This evidence records the local verification used to complete the LeaseForge provider support gate for ISC Kea DHCP.

## Scope

The Kea provider gate covers:

- provider metadata in `config/providers/kea/provider.json`
- native `kea-dhcp4.conf` rendering
- the `examples/kea-ha3.json` fixture
- unit tests for validation and 3-node HA rendering
- CI validation through `scripts/validate.sh`
- raw, Docker, and Kubernetes documentation
- OS support notes and production limitations

## Verification commands

```bash
python3 bin/leaseforge verify-support
python3 bin/leaseforge validate --config examples/kea-ha3.json
python3 bin/leaseforge render --config examples/kea-ha3.json --out /tmp/leaseforge-render-test --server all
python3 -m unittest discover -s tests -v
```

Expected result: all commands pass.

## Limits

This is repository-level evidence for rendering, validation, and documented deployment paths. Live Kea daemon startup and OS-lab testing remain tracked separately in the operating-system support matrix.

