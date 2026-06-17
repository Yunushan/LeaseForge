# Configuration

- `examples/kea-ha3.json` is the main editable cluster spec.
- `config/providers/*/provider.json` records provider capabilities and intended use.
- `config/support/*.json` tracks the 30-provider and OS support goals used by `leaseforge verify-support`.

Render configs with:

```bash
python3 bin/leaseforge render --config examples/kea-ha3.json --out rendered --server all
```
