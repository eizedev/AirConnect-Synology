#!/bin/sh
# Download the upstream release pinned in upstream.json, check it against the
# pinned checksum and unpack it into bin/.
#
# Everything that touches upstream's programs goes through here, so what CI
# starts (tests/start_binaries.sh) and what is packaged are the same files. A
# release once shipped programs its download tooling had damaged while
# unpacking (AirConnect-Synology issue #107); unzip checks each file and
# stops instead.
#
# The upstream repository is read from INFO. Keep this file identical in
# AirConnect-Synology and SpotConnect-Synology.
#
# Usage: ./fetch-upstream.sh   (needs curl, jq and unzip)

set -eu

cd "$(dirname -- "$0")"
PIN=../../upstream.json
UPSTREAM_URL=$(sed -n 's/^maintainer_url="\(.*\)"$/\1/p' INFO)
TAG=$(jq -r .tag "$PIN")
ASSET=$(jq -r .asset "$PIN")
EXPECTED=$(jq -r .sha256 "$PIN")

ZIP=$(mktemp)
trap 'rm -f "$ZIP"' EXIT
curl -fsSL -o "$ZIP" "${UPSTREAM_URL}/releases/download/${TAG}/${ASSET}"

if command -v sha256sum >/dev/null 2>&1; then
    ACTUAL=$(sha256sum "$ZIP")
else
    ACTUAL=$(shasum -a 256 "$ZIP")
fi
ACTUAL=${ACTUAL%% *}
if [ "$ACTUAL" != "$EXPECTED" ]; then
    echo "Checksum mismatch for ${ASSET} (tag ${TAG}): expected ${EXPECTED}, got ${ACTUAL}." >&2
    echo "If upstream published this tag again on purpose, verify the new contents yourself, then update sha256 in upstream.json." >&2
    exit 1
fi

mkdir -p bin
unzip -q -o "$ZIP" -d bin
echo "Unpacked ${ASSET} (tag ${TAG}, sha256 ${ACTUAL}) into bin/"
