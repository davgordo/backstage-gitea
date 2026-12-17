# RHDH Packaging

Packages the upstream Gitea catalog provider with RHDH location keys, enhanced scaffolder module, and GitHub-authored Template compatibility module as **RHDH dynamic plugins** and publishes them to the `@${GITEA_NPM_SCOPE}` Gitea npm registry.

## Build versions

See [CF-IDP configuration and qualification](catalog/qualification.md) for the exact tested prerelease packages, migration and recovery.

| Plugin | Source | Version (RHDH 1.10.1 / Backstage 1.49.4) |
|---|---|---|
| `@${GITEA_NPM_SCOPE}/plugin-catalog-backend-module-gitea-dynamic` | Upstream 0.1.10 with the URL key adapter | 0.1.10-rhdh.1.10.1.2 |
| `@${GITEA_NPM_SCOPE}/plugin-scaffolder-backend-module-gitea-dynamic` | Local custom source based on upstream 0.2.19 | 0.2.19-rhdh.1.10.1.10 |
| `@${GITEA_NPM_SCOPE}/plugin-catalog-backend-module-gitea-github-compat-dynamic` | Local Template compatibility module | 0.1.0-rhdh.1.10.1.3 |

All three packages have `@backstage/*` dependencies migrated to `peerDependencies` for RHDH compatibility.
Published versions use the suffix `-rhdh.<target-version>.<revision>` to make
their intended RHDH runtime and custom packaging revision explicit.

## Verified compatibility release: 0.1.0-rhdh.1.10.1.3

Published on 2026-10-09 from [source commit b4ecbb2](https://github.com/davgordo/backstage-gitea/commit/b4ecbb2).
This revision preserves the Gitea branch during `catalog:register` URL resolution
by supplying a relative catalog path in opted-in templates when no explicit path exists.

- Package: `@nusun/plugin-catalog-backend-module-gitea-github-compat-dynamic@0.1.0-rhdh.1.10.1.3`
- [Registry tarball](https://gitea.apps.cluster.lab.nusun.us/api/packages/nusun/npm/%40nusun%2Fplugin-catalog-backend-module-gitea-github-compat-dynamic/-/0.1.0-rhdh.1.10.1.3/plugin-catalog-backend-module-gitea-github-compat-dynamic-0.1.0-rhdh.1.10.1.3.tgz)
- Integrity: `sha256-Fqh1rmZkYQBJbxIdsQxBeRm02aK3jlurCiAqNHvGP3s=`
- SHA-256 (hex): `16a875ae66646100496f121db10c417919b4d9a2b78e5bab0a202a347bc63f7b`
- Validation: 15 tests across 2 suites, lint, and build passed under Node.js 24.21.0.
  The existing publishing pipeline fetched and verified package identity and structure;
  an independent registry fetch matched the built tarball byte-for-byte.
- Catalog `0.1.10-rhdh.1.10.1.1` and scaffolder `0.2.19-rhdh.1.10.1.7` were reused unchanged.
- [GitOps PR #10](https://github.com/nusun-lab/platform-components/pull/10) changes only
  the compatibility package URL and integrity; both YAML layers were parsed and all
  unrelated settings checked for equality. Merge and normal portal reconciliation/rollout
  remain pending. No cluster deployment or Domain golden-path rerun was performed.

## Directory Layout

```
rhdh-packaging/
├── .npmrc                          # Reference template — never filled with secrets
├── .gitignore
├── README.md                       # this file
├── dynamic-plugins.yaml            # Template — plugin manifest (not modified by publish script)
├── values-rhdh.yaml                # Template — Helm values for RHDH deployment
├── scripts/
│   ├── prepare-package.mjs         # Shared npm package metadata transformation
│   └── publish-all-plugins.sh      # Unified pipeline: stage → publish → validate → update config
└── smoke-test/
    ├── direct-gitea-template.yaml  # Direct action smoke test
    ├── github-compat-template.yaml # GitHub-shaped mutation smoke test
    └── skeleton/                   # Minimal workspace inputs
```

Generated artifacts (git-ignored):
- `dist-rhdh/` — npm tarballs and SHA-256 sidecars
- `dynamic-plugins-root/` — staged npm package directories
- `dist-config/` — deployment-ready `values-rhdh.yaml`, `dynamic-plugins.yaml`, and `npmrc`

## Prerequisites

1. **Node.js** v24, **npm** 10+, and **yq** v4+
2. **`.env`** file at the project root with:
   ```env
   GITEA_BASE_URL=https://gitea.example.com
   GITEA_TOKEN=<your-personal-access-token>
   GITEA_NPM_SCOPE=<your-npm-scope>
   ```
   `GITEA_NPM_SCOPE` is the npm scope/organization (e.g., `nusun`) used for published package names (`@$GITEA_NPM_SCOPE/...`).

## Targeting a Different RHDH Version

Dynamic plugin compatibility follows the complete runtime package set, not
just the RHDH version number:

```text
RHDH version -> Backstage version -> matching upstream plugin versions
```

Do not automatically use the latest Gitea plugin releases. First identify the
Backstage version used by the target RHDH release, then use the Gitea module
versions contained in that exact Backstage release.

For example, RHDH `1.10.1` uses Backstage `1.49.4`, which contains:

| Module | Matching upstream version |
|---|---|
| `@backstage/plugin-catalog-backend-module-gitea` | `0.1.10` |
| `@backstage/plugin-scaffolder-backend-module-gitea` | `0.2.19` |

To target another RHDH version:

1. Find the target RHDH release branch or tag in the
   [`redhat-developer/rhdh`](https://github.com/redhat-developer/rhdh)
   repository.
2. Read `backstage.json` from that release to find its Backstage version.
3. Inspect the matching Backstage tag to identify the catalog and scaffolder
   Gitea module versions and their `@backstage/*` dependency versions.
4. Rebase or compare the local scaffolder customizations against that upstream
   scaffolder module version. Preserve the local actions, but review any
   material upstream source changes before carrying them forward.
5. Update `scaffolder-backend-module-gitea/package.json`:
   - Set the package version to
     `<upstream-version>-rhdh.<target-rhdh-version>.<revision>`.
   - Align `dependencies`, `peerDependencies`, and `devDependencies` with the
     target Backstage release.
6. Update `CATALOG_SOURCE_VERSION` and `CATALOG_VERSION` in
   `scripts/publish-all-plugins.sh`:

   ```bash
   CATALOG_SOURCE_VERSION="<matching-upstream-version>"
   CATALOG_VERSION="<matching-upstream-version>-rhdh.<target-rhdh-version>.<revision>"
   ```

7. Update the version table and Node.js prerequisite in this README.
8. Run the module build, lint, and tests before publishing:

   ```bash
   cd scaffolder-backend-module-gitea
   npm install --no-package-lock
   npm run build
   npm run lint
   npm test -- --runInBand
   ```

9. Run the publishing pipeline and deploy using the newly generated
   `dist-config/` files.
10. Run the RHDH smoke-test template against the target RHDH installation.

Increment the final revision component whenever packaging, metadata, or local
source changes require a new artifact for the same RHDH target. For example:

```text
0.2.19-rhdh.1.10.1.2 -> 0.2.19-rhdh.1.10.1.3
```

## One-Command Pipeline

```bash
cd rhdh-packaging
./scripts/publish-all-plugins.sh
```

This runs 6 steps end-to-end:

| Step | Action |
|---|---|
| **A) Stage catalog** | Fetch from npmjs and stage as an RHDH-compatible npm package |
| **B) Stage scaffolder** | Build from local source and stage as an RHDH-compatible npm package |
| **C) Stage compatibility** | Build the local Template processor catalog module |
| **D) Publish** | Push all three as `@${GITEA_NPM_SCOPE}/*-dynamic` to the Gitea npm registry (skips if already published) |
| **E) Validate** | Fetch back from registry, strictly verify package identity and structure, and compute integrity |
| **F) Generate config** | Render versions, SHA-256 hashes, registry URLs, and deployment npm credentials into `dist-config/` |

All three plugins pass through the same package-staging function. The pipeline
creates standard npm packages directly; it does not construct and re-extract
intermediate RHDH tarballs.

## Deploying to RHDH

### 1. Create the npmrc secret

```bash
# First, generate the config by running the publish script
cd rhdh-packaging && ./scripts/publish-all-plugins.sh

# Then create the secret from the generated npmrc
kubectl create secret generic rhdh-npm-scope \
  --from-literal=npmrc="$(cat rhdh-packaging/dist-config/npmrc)" \
  -n rhdh
```

### 2. Create the Gitea token secret

```bash
kubectl create secret generic rhdh-gitea-secrets \
  --from-literal=GITEA_TOKEN=<your-personal-access-token> \
  -n rhdh
```

The token needs `repo` and `webhook` scopes.

### 3. Deploy with Helm

Use the **generated** config from `dist-config/`, not the templates:

```bash
helm upgrade --install rhdh redhat-developer-hub/rhdh \
  -f rhdh-packaging/dist-config/values-rhdh.yaml
```

**Before deploying**, edit `dist-config/values-rhdh.yaml` to replace `<GITEA_HOST>` in the embedded app-config section with your Gitea hostname.

### 4. Smoke test

Import both `smoke-test/direct-gitea-template.yaml` and `smoke-test/github-compat-template.yaml` into RHDH. Follow `smoke-test/README.md` to verify direct actions and processed GitHub-shaped actions.

## Gitea Configuration

The **generated** `dist-config/values-rhdh.yaml` includes app config for the Gitea integration.
After running the publish script, edit the generated file to replace `<GITEA_HOST>` with your actual Gitea hostname:

```yaml
integrations:
  gitea:
    - host: gitea.example.com
      baseUrl: https://gitea.example.com
      apiBaseUrl: https://gitea.example.com/api/v1
      # Backstage treats password without username as a Gitea HTTP token.
      password: ${GITEA_TOKEN}
```

The original templates (`values-rhdh.yaml`, `dynamic-plugins.yaml`) are never modified by the publish script.

## Troubleshooting

| Problem | Fix |
|---|---|
| `E409` on publish | Version already exists on registry — rerun to confirm, or bump version |
| Integrity mismatch in RHDH | Re-run `publish-all-plugins.sh` to regenerate `dist-config/` files |
| Network timeout during publish | Re-run the script from the same directory |
