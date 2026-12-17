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
git checkout -q --detach 65c297e8b94ef585071c4f47f2e5f5577da41a7c
export GITEA_NPM_SCOPE=nusun
# This string is part of publishConfig in the historical package.json.
export GITEA_NPM_REGISTRY=https://gitea.apps.cluster.lab.nusun.us/api/packages/nusun/npm/
bash rhdh-packaging/scripts/pack-scaffolder.sh "$out"
NODE_PATH=$PWD/scaffolder-backend-module-gitea/node_modules node --test rhdh-packaging/catalog/locationKeys.test.cjs
prep=$PWD/rhdh-packaging/scripts/prepare-package.mjs
name=@nusun/plugin-catalog-backend-module-gitea
(
  cd "$work"
  npm pack --silent --ignore-scripts @backstage/plugin-catalog-backend-module-gitea@0.1.10
  echo 'e61977e43d206f043c70d1be8c6d63a0c6c4bf4b356e6c071699a1e4472427e9  backstage-plugin-catalog-backend-module-gitea-0.1.10.tgz' | sha256sum -c -
  tar xzf backstage-plugin-catalog-backend-module-gitea-0.1.10.tgz
  cd package
  node "$prep" package.json "$name-dynamic" 0.1.10-rhdh.1.10.1.2.qual.273d90d "$GITEA_NPM_REGISTRY"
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
# The original npm publisher used zlib instead of Node's current compressor.
python3 - "$file" <<'PY'
import gzip, pathlib, sys
path = pathlib.Path(sys.argv[1])
data = bytearray(gzip.compress(gzip.decompress(path.read_bytes()), compresslevel=9, mtime=0))
data[9] = 255  # portable gzip OS field
path.write_bytes(data)
PY
sha256sum -c - <<'SUMS'
97fe50955a474ea91ee230746dce8b2d5568181a1c0e8eb7d929dd5334f6e95e  nusun-plugin-catalog-backend-module-gitea-dynamic-0.1.10-rhdh.1.10.1.2.qual.273d90d.tgz
dd11bfc9a73c122f4d2cefd4d68ca84246ff66985088070ff3b2b7620caa0f3f  nusun-plugin-scaffolder-backend-module-gitea-dynamic-0.2.19-rhdh.1.10.1.10.qual.65c297e.tgz
16a875ae66646100496f121db10c417919b4d9a2b78e5bab0a202a347bc63f7b  nusun-plugin-catalog-backend-module-gitea-github-compat-dynamic-0.1.0-rhdh.1.10.1.3.tgz
SUMS
