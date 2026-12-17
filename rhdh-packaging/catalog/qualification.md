# Using the GitHub-authored CF-IDP templates on Gitea

[Templates #73](https://github.com/contract-first-idp/software-templates/pull/73)
at `b63ae5f14c2ab9b34c44b60b5f29da858f4d9049` and
[charts #34](https://github.com/contract-first-idp/developer-charts/pull/34)
at `cbd0e6b53d47fa10d580b18736bc2e012a0f4c6c` were the final inputs.
The template Git tree was `3e3547b40a0f615bbe10bcc761aba078ed909b7d`,
including skeleton tree `36da933a88a386111c746b56c21533989288a560`.
Use the entire tree. The seven Template specs read from GitHub matched source.
The Gitea processor translates only opted-in Templates at ingestion.

See the [historical dual-provider delivery record](delivery.md), [stock discovery comparison](stock-discovery.md) and [current RHDH manifest](qualification-plugins.yaml).

## Installation contract

* GitHub uses the normal GitHub integration, Scaffolder GitHub actions and
  shared Roadie utilities. Grant the installation repository creation, contents,
  team access, branch protection, webhook and PR permissions for the relevant
  organizations and target repositories. Leave compatibility off.
* Gitea uses the same Roadie actions, the three dynamic modules below and
  a trusted target with `spec.platform.tenantScm.provider: gitea` and its
  `host`. Configure the platform configuration repository on Gitea as well.
  Supply a Gitea account with repository, branch protection, preconfigured
  team, webhook and PR rights. Use secret references. The example assumes
  the default branch is main. Allow outbound webhook delivery to GitOps and
  Tekton and verify TLS trust. The generated repositories are public.
* Prepare organization teams `domain-maintainers` and `domain-contributors`
  with code and PR write access and `domain-viewers` with read access.
  Gitea maps maintain and push to write. This does not grant GitHub's
  distinct maintain role. The templates request a protected main branch,
  zero required approvals and no direct pushes. The optional protected push rule below belongs to installation configuration.
* Install the three pinned packages as replacements for the corresponding
  modules. Preserve unrelated plugins. Keep the image's dependency search
  path intact, including `p-limit` for discovery. Check backend loader logs,
  `/api/scaffolder/v2/actions` and the stored Template steps. The package
  suffix reflects the build line. The tested image was RHDH 1.10.8 with
  the 1.49.4 Backstage plugin set, Node 24.22.1, integration 2.0.0,
  catalog backend 3.5.1, Scaffolder 3.3.1 and Roadie utils 4.1.2.

| Module | Source | Tested package version | SHA-256 |
|---|---|---|---|
| Discovery | npm `@backstage/plugin-catalog-backend-module-gitea@0.1.10` | 0.1.10-rhdh.1.10.1.1 | `2127ffdd80c4a69275352d76412a5f56419196d0ea219bd098f08caec946d466` |
| Scaffolder | `2340d1cd01c926e18413436d69ed7d1fbcf9217d` | 0.2.19-rhdh.1.10.1.11.qual.2340d1c | `26e2c762384804c0da98cfa16914fea6596624d6a455473feacfdf666043fe64` |
| Compatibility | `b4ecbb2ac7a4c0340a4a94ef63992154eb0e462a` | 0.1.0-rhdh.1.10.1.3 | `16a875ae66646100496f121db10c417919b4d9a2b78e5bab0a202a347bc63f7b` |

The lab serves the unchanged discovery and compatibility packages from its
npm registry and the Scaffolder prerelease from its generic registry. Use
the URLs and base64 SHA-256 integrities in the manifest. The [earlier package
ledger](https://github.com/davgordo/backstage-gitea/blob/42c0e3e39ae54c1b77e621fee66ce263f9e9ce61/rhdh-packaging/catalog/qualification.md) identifies the separate delivery run.

Example application config follows. Repeat the provider entry with a unique
key for each organization needed for recovery, including the organization
hosting the templates if they have no static root.

```yaml
integrations:
  gitea:
    - host: git.example.org
      baseUrl: https://git.example.org
      username: ${GITEA_USERNAME}
      password: ${GITEA_TOKEN}
gitea:
  githubCompatibility:
    enabled: true
    templates:
      annotation: backstage-gitea.io/github-compatible
      allowedHosts:
        - {from: github.com, to: git.example.org}
catalog:
  providers:
    gitea:
      tenant:
        host: git.example.org
        organization: tenant
        branch: main
        catalogPath: catalog-info.yaml
        schedule:
          frequency: {minutes: 5}
          timeout: {minutes: 3}
          initialDelay: {seconds: 15}
```

## Ownership, recovery and removal

The native publisher returns a GitHub URL ending in `/blob/main`. Leave
`catalogInfoPath` unset. The default absolute path resolves the registered URL to
`/tree/main/catalog-info.yaml` while GitHub discovery uses
`/blob/main/catalog-info.yaml`. The
Gitea publisher returns `/src/branch/main/` and the processor supplies the
relative filename. Discovery constructs URLs independently. Upstream 0.1.10
checks file existence against the repository's default branch before emitting
the configured branch URL. Align these branches and use a relative discovery
path. Review which repositories are readable before enabling an organization.

Upstream discovery uses a provider key. Saved and configured URLs use a
URL key. At the same generated Location the existing root can keep its
source and emit a conflict at each scan. First registration can still save
the URL, return the entity and support normal refresh. Inspect `locations`,
`refresh_state.location_key` and `refresh_state_references` read-only when
diagnosing ownership. Check the actual finalized definition and relations.
Use kind, namespace and name across recovery. A UID can change.

Prefer a single source URL and branch. Static template bootstrap can coexist
with organization discovery. Removing just that redundant static URL leaves
recovery to discovery on the next scan. This assumes the integration can
read the template repository. An organization scan can include archives.
Archiving is insufficient for retirement.

If a task fails, inspect task events, repository contents, the actual branch,
the location store and processing errors. A 400 after a successful save can
leave a location. Fix the descriptor in Git, check relative references and
allow refresh. Repeating registration can return 409. Register only if the
exact location is missing. Do not rerun publication over an existing repo.
An empty catalog requires explicit discovery coverage or restored static
locations. Removing a saved root can briefly remove the entity before an
eligible discovery source reconstructs it. To decommission, remove saved and static roots and retire the descriptor from
discovery. Verify absence after a complete scan and processing cycle.

## Historical qualification before the GitHub installation change

The packaged discovery rows below used the earlier URL-key adapter.
The [follow-up](stock-discovery.md) explains its removal.

The disposable backend used the same RHDH image as the portal, separate
SQLite stores, and real catalog and Scaffolder plugins. The normal portal
and its PostgreSQL catalog were left unchanged. Package distributions were
downloaded, verified and loaded as Backstage modules. A second check through
`dynamicPluginsFeatureLoader` logged all three package directories and
repeated PR selection and discovery. The following results are specific to
that environment.

| Scenario | Observation |
|---|---|
| GitHub outside discovery | Registration `1dbcc354-5328-45bf-8cd3-42afacf0127c` saved the GitHub root. All seven Templates finalized. Domain `acb8de9c-27ab-456c-b8ba-faf94d721a89` failed on repository creation. At that point the installed App granted only metadata and contents read. See the follow-up for the new installation test. |
| Original provider | Config first or explicit first caused conflicting generated Location warnings on every scan. Discovery first retained ownership even after registration succeeded. The upstream 0.1.19 source still used the provider name as location key. |
| Packaged discovery | Registration `98c9e45b-16dc-4da1-b0af-ec864c960a71` and a configured static root both converged to the provider on the next full scan. No same-URL conflict. A different file and URL claiming a separate test Resource still raised warnings. |
| Discovery first | Registration `bfec0b6c-c354-49af-9172-44c1c73f845a` succeeded. Repeating it returned 409. After unregister and another scan, the same Resource UID remained. |
| Partial save | Task `ce1ebbb6-be40-4100-9bab-26a403d18cd0` returned 400 on a missing descriptor. Its saved URL survived. Adding the file created the Resource automatically. |
| Refresh and recovery | A merged API descriptor and referenced specification update appeared under the original API UID. A fresh store with only organization discovery reconstructed 14 repository roots and all seven Templates. |
| PR update | Two open branches reproduced PATCH of a global ID from the wrong result. Updated package task `6a8a6a17-6009-46dc-acc4-a0f507760a7e` updated PR 1 and preserved PR 2. Dynamic loader repeat `0a6e5934-a2ff-4f31-aa1d-cef91dbbc43f` agreed. The CF-IDP paths use create mode. |
| Gitea actions | The earlier packages executed all five creation templates, selecting only the requested repository and PR directories. They created protected main branches and team grants. Activation also created the expected PR. Delivery testing used a separate set of repositories created with the preceding Scaffolder and the same template tree. |

## Optional protected push team

The normal templates and restart-based chart need no publisher exception.
A site that commits development selections to a protected System branch
can grant an existing team through installation configuration.

```yaml
scaffolder:
  gitea:
    protectedPush:
      - host: git.example.org
        owner: tenant
        repositorySuffix: '-system'
        branch: main
        team: delivery-publishers
```

During publication the action matches all four fields and attaches the
configured team, requiring write on code and pull requests. The payload
enables only allowlisted pushes. Existing repositories are unchanged.
An unmatched rule leaves normal protected branches closed to direct pushes.
A template cannot choose the team using GitHub bypass inputs. This is a
branch-wide right. Reserve the suffix and restrict team membership to a
trusted writer. Check the team's units and existence first. If attachment
fails after the initial push, the Scaffolder requests protection with no
publisher allowances and fails the task. Inspect the rule and partial team
grants before resuming. Publication is not atomic. If Gitea also rejects
the protection request, the operator must reconcile the rule directly.

## Clean package replay

Use a full Git clone with the qualification commit reachable. From the root run

```sh
bash rhdh-packaging/scripts/reproduce-qualification.sh /tmp/cfidp-artifacts
```

Use an empty destination. Tested on Linux with Node 24.22.1, npm 11.19.1,
Python 3.14.10 and zlib-ng 1.3.1 in compatibility mode. The script checks
out the pinned code, uses npm ci with legacy peer resolution and lifecycle
scripts disabled, runs both module test suites and builds,
checks the upstream tarball and compares all three resulting SHA-256
values. It restores the original npm archives' file modes and gzip
encoding. A different compressor can change integrity even with identical tar
contents. Keep the exact registry bytes for installation. No registry writes
or secrets are needed. The original Scaffolder build used a no-save install
after a lock failure. The final lock was regenerated in an empty directory.
