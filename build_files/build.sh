#!/usr/bin/bash
# Runs every numbered step in order. Each step is its own script so a failure points at one area.
set -euo pipefail

for step in /ctx/[0-9][0-9]-*.sh; do
	echo "::group::=== ${step##*/} ==="
	bash -euxo pipefail "$step"
	echo "::endgroup::"
done
