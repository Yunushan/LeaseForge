# Contributing

Thank you for improving LeaseForge.

## Development workflow

1. Fork the repository.
2. Create a feature branch.
3. Run `make validate`.
4. Add documentation for behavior changes.
5. Open a pull request.

## Style

- Keep the Python CLI dependency-free unless a dependency is strongly justified.
- Prefer safe defaults and explicit production warnings.
- Never include real customer IPs, secrets, tokens, or internal hostnames in examples.
- Use documentation ranges such as `192.0.2.0/24`, `198.51.100.0/24`, and `203.0.113.0/24` in examples.
