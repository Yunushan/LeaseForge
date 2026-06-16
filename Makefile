.PHONY: help validate render clean package doctor

help:
	@echo "LeaseForge targets"
	@echo "  make validate  - validate examples and render output"
	@echo "  make render    - render default 3-node Kea configs"
	@echo "  make doctor    - show local support info"
	@echo "  make package   - create release tarball"
	@echo "  make clean     - remove generated output"

validate:
	./scripts/validate.sh

render:
	python3 bin/leaseforge render --config examples/kea-ha3.json --out rendered --server all

doctor:
	python3 bin/leaseforge doctor --method raw --dhcp-server kea

clean:
	rm -rf rendered dist build .tmp

package: validate
	mkdir -p dist
	tar --exclude='./dist' --exclude='./.git' -czf dist/leaseforge-$$(cat VERSION).tar.gz .
