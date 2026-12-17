# Gitea suite for Red Hat Developer Hub

Use [dynamic-plugins.yaml](dynamic-plugins.yaml) as the installation manifest.
It pins the three public lab npm downloads and SHA-256 integrity values. The
registry must be reachable and trusted by the installer. To mirror the same
archives, copy the bytes and change only their download URLs in deployment
configuration. A rebuild for a different scope or registry changes metadata
and requires its own immutable versions and verified integrity values.

## Release ledger

The build line targets Backstage 1.49.4 from RHDH 1.10.1. Loading was verified
on RHDH 1.10.8, image ID `sha256:08ee701f88fcc30117219d7c477cc64c13df4c1764c956956e57593ce8164a6e`.
The version suffix identifies the build line. Recheck dependencies before
moving to another image.

| Dynamic package under `@nusun` | Version | SHA-256 of the downloaded archive |
| --- | --- | --- |
| plugin-catalog-backend-module-gitea-dynamic | 0.1.10-rhdh.1.10.1.1 | `2127ffdd80c4a69275352d76412a5f56419196d0ea219bd098f08caec946d466` |
| plugin-scaffolder-backend-module-gitea-dynamic | 0.2.19-rhdh.1.10.1.11 | `9489bf42cb08a94c84b2eadc99fbbc00b061452d2ee9a7268f65800d4317a8fa` |
| plugin-catalog-backend-module-gitea-github-compat-dynamic | 0.1.0-rhdh.1.10.1.4 | `34f3484846c716ab7f6add15b815abadfaaee277023c1d518331f810458db2b8` |

Discovery packages the upstream `@backstage/plugin-catalog-backend-module-gitea@0.1.10`
distribution unchanged. The build checks the upstream archive hash before
staging it. The two local modules and package transformation come from
[17827bd3af1c202a77ed37788bfe94fff1ad2fed](https://github.com/davgordo/backstage-gitea/tree/17827bd3af1c202a77ed37788bfe94fff1ad2fed).
Use the scripts on the release review branch containing that source.
The Scaffolder fork is based on upstream 0.2.19. Its implementation includes
the existing-team and managed webhook changes from `76f1586`, PR selection
from `c470829` and protected publication through `2340d1c`. The compatibility
processor implementation remains `b4ecbb2`.

The three registry downloads loaded once each in a temporary backend using
RHDH dynamic feature discovery and Roadie utilities. The action list contained
all four Gitea actions. Compared with the [stock discovery and publisher
tests](catalog/stock-discovery.md), all 11 discovery, 17 Scaffolder and nine
compatibility distribution files were identical. Only repository and version
metadata changed in the two local packages. The [paired delivery run](catalog/delivery.md)
used earlier packages. No delivery rerun or shared portal cutover is claimed.

## Install

1. Merge the three `plugins` entries into the installation's dynamic plugin
   ConfigMap. Preserve unrelated entries and defaults. Remove older copies
   of the same modules. Keep the installation's normal Roadie utilities for
   CF-IDP. The deployment needs read access only.
2. Set the [integration, allowed hosts and discovery organizations](catalog/qualification.md#application-configuration).
   Supply credentials through the installation's secret mechanism. Enable
   translation only for the opted-in Gitea path. Keep the GitHub default
   installation on native actions. Check [permissions and dependencies](catalog/qualification.md#installation-contract).
3. Ensure the installer and backend can read the same plugin root and that
   the image resolves `p-limit` and `uuid`. On the tested image use a root
   below `/opt/app-root/src`. Reconcile through the installation's normal
   deployment controller. Confirm the installer verified the integrity pins.
4. Inspect backend loader logs and `/api/scaffolder/v2/actions`. Expect
   `publish:gitea`, `publish:gitea:pull-request`, `gitea:webhook` and
   `gitea:branch-protection:create`. Compare an opted-in processed Template
   with its source. Use the [smoke checks](smoke-test/README.md) on disposable
   repositories. Verify a saved location and the finalized descriptor and
   relative spec after a full discovery scan.
5. For rollback restore the previous three pins and app configuration together.
   Verify startup and source coverage again. Review any grants and hooks
   already written to Git independently.

## Reproduce and verify

Run from the repository root with a clean checkout, Git, Bash, GNU tar and
coreutils, Node 24.22.1, npm 11.19.1, Python 3.14.10 with PyYAML and the
tested zlib-ng 1.3.1 compatibility library. Compression differences can
change archive hashes. The build uses committed sources and lockfiles,
isolated staging, disabled install scripts and legacy peer resolution.
No publishing credential is needed for the following checks.

```sh
out=$(mktemp -d)
rhdh-packaging/scripts/build-release.sh "$out"
python3 -B rhdh-packaging/scripts/test_registry.py
rhdh-packaging/scripts/publish-all-plugins.sh "$out"
```

The last command is read-only by default. It verifies each name, version,
registry and backend entry point, compares downloaded bytes, and checks the
tracked manifest. A missing archive or mismatched integrity fails the check.

## Publish a new version

1. Bump changed modules and lockfiles together. Update their changelogs.
   For a different stock module, update the upstream pin, source digest
   and packaging version in the build and registry scripts. Commit before
   building. Use the same `GITEA_BASE_URL` and `GITEA_NPM_SCOPE` for both
   commands. Defaults target the lab registry and `nusun`.
2. Build and review the archives first. Use a temporary npm user config
   outside the repository with credentials scoped to the exact registry
   path. For example, set `NPM_CONFIG_USERCONFIG` to a restricted file
   containing the following line. Supply the referenced token only to
   the publish step through a secret store.

   ```ini
   //gitea.apps.cluster.lab.nusun.us/api/packages/nusun/npm/:_authToken=${GITEA_TOKEN}
   ```

3. With that npm configuration, run the publisher explicitly. It uses
   the `cf-idp` dist-tag. It skips identical bytes, rejects collisions
   and writes a candidate manifest only after all downloads match.

   ```sh
   rhdh-packaging/scripts/publish-all-plugins.sh "$out" --publish
   diff -u rhdh-packaging/dynamic-plugins.yaml "$out/dynamic-plugins.yaml"
   ```

4. Review expected differences, replace the tracked manifest with the
   verified output, update this ledger, and rerun the read-only check.
   Remove temporary credentials. Never overwrite an existing version or
   adopt a different hash merely to resolve a collision.
