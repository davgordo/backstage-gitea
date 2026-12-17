#!/usr/bin/env bash
# Publish only the reviewed local archives. No build or registry mutation in check mode.
set -euo pipefail
script=$(realpath "$(dirname "$0")")
exec python3 -B "$script/registry.py" "$@"
