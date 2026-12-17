#!/usr/bin/env bash
# Build from a committed source tree without using an existing node_modules or dist.
set -euo pipefail
umask 022
out=$(realpath "${1:?provide an empty output directory}")
mkdir -p "$out"
test -z "$(ls -A "$out")" || { echo 'Output must be empty' >&2; exit 1; }
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"
modules=(scaffolder-backend-module-gitea catalog-backend-module-gitea-github-compat)
git diff --quiet HEAD -- "${modules[@]}" rhdh-packaging/scripts/prepare-package.mjs ||
  { echo 'Commit module and package metadata changes before building' >&2; exit 1; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git archive HEAD -- "${modules[@]}" rhdh-packaging/scripts/prepare-package.mjs | tar xf - -C "$work"
cd "$work"
scope=${GITEA_NPM_SCOPE:-nusun}
host=${GITEA_BASE_URL:-https://gitea.apps.cluster.lab.nusun.us}
registry="${host%/}/api/packages/$scope/npm/"
unset GITEA_TOKEN
stage() {
  local name=$1 version=$2 dir=$3 dest="$work/stage-$1"
  mkdir "$dest"
  cp -r "$dir/dist" "$dir/package.json" "$dest/"
  chmod -R u=rwX,go=rX "$dest"
  node rhdh-packaging/scripts/prepare-package.mjs "$dest/package.json" \
    "@$scope/plugin-$name-dynamic" "$version" "$registry"
  (cd "$dest" && npm pack --silent --ignore-scripts --pack-destination "$out")
}

npm pack --silent --ignore-scripts @backstage/plugin-catalog-backend-module-gitea@0.1.10
echo 'e61977e43d206f043c70d1be8c6d63a0c6c4bf4b356e6c071699a1e4472427e9  backstage-plugin-catalog-backend-module-gitea-0.1.10.tgz' | sha256sum -c -
tar xzf backstage-plugin-catalog-backend-module-gitea-0.1.10.tgz
stage catalog-backend-module-gitea 0.1.10-rhdh.1.10.1.1 package
for module in "${modules[@]}"; do
  (cd "$module"
   npm ci --legacy-peer-deps --ignore-scripts --no-audit --no-fund
   npm test -- --runInBand
   npm run build)
  stage "$module" "$(node -p "require('./$module/package.json').version")" "$module"
done

# Preserve the encoding of the immutable stock archive across npm compressors.
python3 - "$out"/*.tgz <<'PY'
import gzip, pathlib, sys
for name in sys.argv[1:]:
    path = pathlib.Path(name)
    data = bytearray(gzip.compress(gzip.decompress(path.read_bytes()), compresslevel=9, mtime=0))
    data[9] = 255
    path.write_bytes(data)
PY
(cd "$out" && sha256sum *.tgz > SHA256SUMS && cat SHA256SUMS)
