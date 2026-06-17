#!/usr/bin/env bash
set -euo pipefail

python3 bin/leaseforge validate --config examples/kea-ha3.json
python3 bin/leaseforge verify-support
python3 bin/leaseforge render --config examples/kea-ha3.json --out /tmp/leaseforge-render-test --server all
python3 -m json.tool /tmp/leaseforge-render-test/kea1/kea-dhcp4.conf >/dev/null
python3 -m json.tool /tmp/leaseforge-render-test/kea2/kea-dhcp4.conf >/dev/null
python3 -m json.tool /tmp/leaseforge-render-test/kea3/kea-dhcp4.conf >/dev/null
rm -rf /tmp/leaseforge-render-test
echo "Validation OK"
