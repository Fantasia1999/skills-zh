#!/usr/bin/env bash
set -euo pipefail

# backward-compatible wrapper
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
exec "$SCRIPT_DIR/update_from_upstream.sh" "$@"
