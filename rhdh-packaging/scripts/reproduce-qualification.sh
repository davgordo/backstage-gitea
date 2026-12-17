#!/usr/bin/env bash
# Rebuild the tested tarballs. Never installs into a running portal or publishes.
set -euo pipefail
umask 077
out=$(realpath "${1:?supply a new or empty output directory}")
mkdir -p "$out"
test -z "$(ls -A "$out")" || { echo 'Output must be empty' >&2; exit 1; }
root=$(cd "$(dirname "$0")/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git clone -q --no-local "$root" "$work/source"
cd "$work/source"
git checkout -q --detach 2340d1cd01c926e18413436d69ed7d1fbcf9217d
export GITEA_NPM_SCOPE=nusun
# This string is part of publishConfig in the historical package.json.
export GITEA_NPM_REGISTRY=https://gitea.apps.cluster.lab.nusun.us/api/packages/nusun/npm/
bash rhdh-packaging/scripts/pack-scaffolder.sh "$out"
prep=$root/rhdh-packaging/scripts/prepare-package.mjs
name=@nusun/plugin-catalog-backend-module-gitea
(
  cd "$work"
  npm pack --silent --ignore-scripts @backstage/plugin-catalog-backend-module-gitea@0.1.10
  echo 'e61977e43d206f043c70d1be8c6d63a0c6c4bf4b356e6c071699a1e4472427e9  backstage-plugin-catalog-backend-module-gitea-0.1.10.tgz' | sha256sum -c -
  tar xzf backstage-plugin-catalog-backend-module-gitea-0.1.10.tgz
  mkdir stock
  cp -r package/dist package/package.json stock/
  cd stock
  chmod -R u=rwX,go=rX package.json dist
  node "$prep" package.json "$name-dynamic" 0.1.10-rhdh.1.10.1.1 "$GITEA_NPM_REGISTRY"
  npm pack --silent --ignore-scripts --pack-destination "$out"
)
cd catalog-backend-module-gitea-github-compat
npm ci --legacy-peer-deps --ignore-scripts --no-audit
npm run build
npm test -- --runInBand
mkdir "$work/compat"
cp -r dist package.json "$work/compat"
cd "$work/compat"
chmod -R u=rwX,go=rX package.json dist
node "$prep" package.json "$name-github-compat-dynamic" 0.1.0-rhdh.1.10.1.3 "$GITEA_NPM_REGISTRY"
file=$(npm pack --silent --ignore-scripts --pack-destination "$out")
cd "$out"
# Match the gzip encoding of the two existing npm archives.
python3 - "$file" *-catalog-backend-module-gitea-dynamic-*.tgz <<'PY'
import gzip, pathlib, sys
for name in sys.argv[1:]:
    path = pathlib.Path(name)
    data = bytearray(gzip.compress(gzip.decompress(path.read_bytes()), compresslevel=9, mtime=0))
    data[9] = 255  # portable gzip OS field
    path.write_bytes(data)
PY
sha256sum -c - <<'SUMS'
2127ffdd80c4a69275352d76412a5f56419196d0ea219bd098f08caec946d466  nusun-plugin-catalog-backend-module-gitea-dynamic-0.1.10-rhdh.1.10.1.1.tgz
26e2c762384804c0da98cfa16914fea6596624d6a455473feacfdf666043fe64  nusun-plugin-scaffolder-backend-module-gitea-dynamic-0.2.19-rhdh.1.10.1.11.qual.2340d1c.tgz
16a875ae66646100496f121db10c417919b4d9a2b78e5bab0a202a347bc63f7b  nusun-plugin-catalog-backend-module-gitea-github-compat-dynamic-0.1.0-rhdh.1.10.1.3.tgz
SUMS
