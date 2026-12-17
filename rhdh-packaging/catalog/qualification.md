# Using the GitHub-authored CF-IDP templates on Gitea

[Templates #73](https://github.com/contract-first-idp/software-templates/pull/73)
at `b63ae5f14c2ab9b34c44b60b5f29da858f4d9049` and
[charts #34](https://github.com/contract-first-idp/developer-charts/pull/34)
at `cbd0e6b53d47fa10d580b18736bc2e012a0f4c6c` were the final inputs.
The template Git tree was `3e3547b40a0f615bbe10bcc761aba078ed909b7d`,
including skeleton tree `36da933a88a386111c746b56c21533989288a560`.
Use the entire tree. The seven Template specs read from GitHub matched source.
The Gitea processor translates only opted-in Templates at ingestion.

See the [final delivery and lifecycle record](delivery.md) and [tested RHDH manifest](qualification-plugins.yaml).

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
| Discovery | npm 0.1.10 + `273d90d3ed5af109b3e933ddcc07d0fd947ac6d2` | 0.1.10-rhdh.1.10.1.2.qual.273d90d | `97fe50955a474ea91ee230746dce8b2d5568181a1c0e8eb7d929dd5334f6e95e` |
| Scaffolder (historical) | `c47082927a956c1d4efa66b41e744d61fa46b9a2` | 0.2.19-rhdh.1.10.1.9.qual.c470829 | `300f0dfa04df07032aaab6848afaec4597f51348c6db86597497c7980edb6244` |
| Scaffolder (final) | `65c297e8b94ef585071c4f47f2e5f5577da41a7c` | 0.2.19-rhdh.1.10.1.10.qual.65c297e | `dd11bfc9a73c122f4d2cefd4d68ca84246ff66985088070ff3b2b7620caa0f3f` |
| Compatibility | `b4ecbb2ac7a4c0340a4a94ef63992154eb0e462a` | 0.1.0-rhdh.1.10.1.3 | `16a875ae66646100496f121db10c417919b4d9a2b78e5bab0a202a347bc63f7b` |

The two qualification tarballs use the existing Gitea generic registry
`/api/packages/nusun/generic/<name>/<version>/<name>-<version>.tgz`,
with names `nusun-plugin-catalog-backend-module-gitea-dynamic` and
`nusun-plugin-scaffolder-backend-module-gitea-dynamic`. The unchanged
compatibility tarball is linked from the packaging README. Check each download
against the recorded digest. Use the base64 SHA-256 integrity in the RHDH
dynamic plugin manifest. Standard publishing uses the npm registry.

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
`catalogInfoPath` unset. The default absolute path preserves main. The
Gitea publisher returns `/src/branch/main/` and the processor supplies the
relative filename. Discovery constructs URLs independently. Upstream 0.1.10
checks file existence against the repository's default branch before emitting
the configured branch URL. Align these branches and use a relative discovery
path. Review which repositories are readable before enabling an organization.

The packaged provider keeps the upstream scan, provider name and full
snapshots. Each URL Location now has the exact `url:<target>` conflict key
used by Backstage registration. A saved location can exist independently of
the provider reference. Outside discovery the location store supplies the
root. In the tested backend an overlapping full scan took ownership, in
either arrival order, including a static root at the same URL. Different
sources claiming the same entity still conflict. Use one URL and branch.
Avoid competing definitions at independent URLs.

Inspect `locations`, `refresh_state.location_key`, and the source and target
references in `refresh_state_references` in a read-only diagnostic session
if ownership is unclear. Verify both the root and finalized children. Old
provider-owned roots can be pruned and recreated on first scan after upgrade.
Record references before upgrading and allow processing to finish. Treat UIDs
as disposable during migration and disaster recovery. Maintain a backup of the
previous plugin pins and restore them together for rollback.

If a task fails, inspect task events, repository contents, the actual branch,
the location store and processing errors. A 400 after a successful save can
leave a location. Fix the descriptor in Git, check relative references and
allow refresh. Repeating registration can return 409. Register only if the
exact location is missing. Do not rerun publication over an existing repo.
An empty catalog requires explicit discovery coverage or restored static
locations. Removing a registration alone leaves a discovered source. To
decommission, remove saved and static roots and retire the descriptor from
discovery. Verify absence after a complete scan and processing cycle.

## First qualification on 17 December 2026, before the installation change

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
| Gitea actions | The final packages executed all five creation templates, selecting only the requested repository and PR directories. They created protected main branches and team grants. Activation also created the expected PR. Delivery testing used a separate set of repositories created with the preceding Scaffolder and the same template tree. |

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
trusted writer. Check the team's units and existence first. As with other
team grants, a failed attachment can leave a partially published repository.

## Clean package replay

Use a full Git clone with the qualification commit reachable. From the root run

```sh
bash rhdh-packaging/scripts/reproduce-qualification.sh /tmp/cfidp-artifacts
```

Use an empty destination. Tested on Linux with Node 24.22.1, npm 11.19.1,
Python 3.14.10 and zlib-ng 1.3.1 in compatibility mode. The script checks
out the pinned code, uses npm ci with legacy peer resolution and lifecycle
scripts disabled, runs both module test suites and builds plus the discovery
tests, checks the upstream tarball and compares all three resulting SHA-256
values. It restores the compatibility archive's original file modes and gzip
encoding. A different compressor can change integrity even with identical tar
contents. Keep the exact registry bytes for installation. No registry writes
or secrets are needed. The original Scaffolder build used a no-save install
after a lock failure. The final lock was regenerated in an empty directory.
