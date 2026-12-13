#!/usr/bin/env bash
# Install Pi only. Install Pi packages from their own checkouts.
set -euo pipefail
check=0
for arg in "$@"; do
  case "$arg" in
    --check) check=1 ;;
    -h|--help) echo 'Usage: ./bootstrap.sh [--check]'; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done
for tool in node npm; do
  command -v "$tool" >/dev/null || { echo "Missing prerequisite: $tool" >&2; exit 1; }
done
node -e 'if(Number(process.versions.node.split(".")[0]) < 26) { console.error("Use Node 26 or newer for Pi"); process.exit(1); }'
if [[ "$check" = 1 ]]; then
  echo 'Pi prerequisites found. No software installed.'
  exit 0
fi
if ! command -v pi >/dev/null; then
  npm install -g @earendil-works/pi-coding-agent@1.5.2
fi
printf 'Configure your Pi provider and model with /login and /model.\n'
