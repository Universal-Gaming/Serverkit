#!/usr/bin/env bash
set -euo pipefail
base=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
cat > "$tmp/bin/ksvalidator" <<'MOCK'
#!/bin/bash
[[ $1 == -v && $2 == RHEL9 && -f $3 ]]
MOCK
cat > "$tmp/bin/mkksiso" <<'MOCK'
#!/bin/bash
set -eu
[[ $# == 6 && $1 == --add && -d $2 && $3 == --ks && -f $4 ]]
cp "$5" "$6"
MOCK
chmod +x "$tmp/bin/"*
export PATH="$tmp/bin:$PATH"
printf fixture > "$tmp/input.iso"
sha=$(sha256sum < "$tmp/input.iso"); sha=${sha%% *}
bash "$base/scripts/build-iso.sh" "$tmp/input.iso" "$sha" "$tmp/output.iso"
cmp "$tmp/input.iso" "$tmp/output.iso"
if bash "$base/scripts/build-iso.sh" "$tmp/input.iso" "$sha" "$tmp/output.iso"; then exit 1; fi
if bash "$base/scripts/build-iso.sh" "$tmp/input.iso" "$(printf '%064d' 0)" "$tmp/bad.iso"; then exit 1; fi
[[ ! -e $tmp/bad.iso ]]
echo 'PASS: payload arguments, checksum rejection, overwrite protection'
