#!/usr/bin/env bash
# Build the registry tarball from a clean checkout. Does not publish.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
out=$(realpath "${1:?output directory}")
mkdir -p "$out"
cd "$root/scaffolder-backend-module-gitea"
git diff --quiet HEAD -- . ../rhdh-packaging/scripts || { echo "Commit changes before packaging" >&2; exit 1; }
v=$(node -p 'require("./package.json").version').qual.$(git rev-parse --short=7 HEAD | cut -c1-7)
scope=${GITEA_NPM_SCOPE:?set GITEA_NPM_SCOPE}
registry=${GITEA_NPM_REGISTRY:?set GITEA_NPM_REGISTRY}
npm ci --ignore-scripts --legacy-peer-deps --no-audit
npm test -- --runInBand
npm run build
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
cp -r package.json dist "$stage/"
cd "$stage"
node "$root/rhdh-packaging/scripts/prepare-package.mjs" package.json \
  "@$scope/plugin-scaffolder-backend-module-gitea-dynamic" "$v" "$registry"
file=$(npm pack --ignore-scripts --silent --pack-destination "$out")
sha256sum "$out/$file"
