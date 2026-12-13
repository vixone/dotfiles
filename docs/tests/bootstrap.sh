#!/usr/bin/env bash
# Run from the chezmoi source root. No real installer runs.
set -euo pipefail

tmp=$(mktemp -d)
trap '/bin/rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
cp bootstrap.sh "$tmp/bootstrap.sh"
export HOME="$tmp" PATH="$tmp/bin" NPM_ARGS="$tmp/npm-args"
unset BASH_ENV

printf '#!/bin/bash\nexit 0\n' > "$tmp/bin/node"
printf '#!/bin/bash\nprintf "%%s\\n" "$@" >> "$NPM_ARGS"\n' > "$tmp/bin/npm"
/bin/chmod +x "$tmp/bin/node" "$tmp/bin/npm"

cd "$tmp"
/bin/bash ./bootstrap.sh --help > /dev/null
if /bin/bash ./bootstrap.sh --with-rig > /dev/null 2>&1; then
  echo 'Expected the retired --with-rig option to fail' >&2
  exit 1
fi
/bin/bash ./bootstrap.sh --check
[[ ! -e "$NPM_ARGS" ]]

/bin/bash ./bootstrap.sh
/usr/bin/diff -u <(printf '%s\n' install -g @earendil-works/pi-coding-agent@1.5.2) "$NPM_ARGS"

printf '#!/bin/bash\nexit 0\n' > "$tmp/bin/pi"
/bin/chmod +x "$tmp/bin/pi"
/bin/rm "$NPM_ARGS"
/bin/bash ./bootstrap.sh
[[ ! -e "$NPM_ARGS" ]]
echo 'Pi bootstrap checks passed'
