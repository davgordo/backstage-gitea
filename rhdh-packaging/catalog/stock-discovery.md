# Stock Gitea discovery on RHDH, 17 December 2026

**Use upstream 0.1.10.** Same-URL warnings and different source ownership
occurred. Neither prevented registration, refresh, recovery or removal in
these tests. The earlier adapter let discovery take ownership. That change
to retirement semantics has no demonstrated functional benefit here.

## Controlled comparison

The [paired delivery run](delivery.md) used adapted catalog
`0.1.10-rhdh.1.10.1.2.qual.273d90d`. The earlier stock observation showed
conflicts but did not follow the fixture through its lifecycle. The focused
test below held the paired run's Scaffolder `0.2.19-rhdh.1.10.1.10.qual.65c297e`
(`65c297e8b94ef585071c4f47f2e5f5577da41a7c`, SHA-256
`dd11bfc9a73c122f4d2cefd4d68ca84246ff66985088070ff3b2b7620caa0f3f`)
and compatibility `0.1.0-rhdh.1.10.1.3` constant. The publisher fix below
was tested separately after the lifecycle comparison.

* Canonical templates `b63ae5f14c2ab9b34c44b60b5f29da858f4d9049` mirrored on
  main, tree `3e3547b40a0f615bbe10bcc761aba078ed909b7d` including skeleton
  `36da933a88a386111c746b56c21533989288a560`. Chart source
  `cbd0e6b53d47fa10d580b18736bc2e012a0f4c6c` belongs to the paired delivery
  run. This comparison needed no application builds or chart installation.
* RHDH 1.10.8 image ID `sha256:08ee701f88fcc30117219d7c477cc64c13df4c1764c956956e57593ce8164a6e`,
  Backstage 1.49.4 line, Roadie utilities 4.1.2 and separate SQLite stores.
  The dynamic loader logged one Gitea catalog module, one compatibility module
  and one Gitea Scaffolder. Checked package integrity, installed files and
  `./dist/index.cjs.js`. All 11 discovery distribution files matched upstream
  npm 0.1.10 (archive SHA-256 `e61977e43d206f043c70d1be8c6d63a0c6c4bf4b356e6c071699a1e4472427e9`).
  The [historical ledger](qualification.md#historical-stock-and-publisher-test-packages) records the stock package, compatibility
  and replacement Scaffolder digests.
* One service identity throughout the isolated org `cfstockq`. Provider
  `gitea-provider:fixture` read `main`, path `catalog-info.yaml`, 12 s frequency,
  10 s timeout, 3 s initial delay, 3 s processing interval, orphan deletion.
  Static root `software-templates/src/branch/main/catalog-info.yaml` also
  in scope. Opted-in compatibility mapped github.com to the trusted Gitea host.
  No alternate discovery module or action rewrite in the harness.

## Reproduction and results

Provision Domain, System and API using the seven-template distribution.
Use the same Git sources in separate stores. Use a single-step `catalog:register`
probe with the publisher's directory URL to isolate the registration step on
an existing repository. Observe completed provider scans and finalized entities,
saved locations and backend source references. Keep credentials and coverage
constant when restarting a store. No forced refresh or database repair.

| Operation | Result and native evidence |
| --- | --- |
| Register, then start discovery on that store | API task `8a8034d4-51fa-437e-b3d3-e490fa26b078` completed. After two scans `DefaultLocationStore` retained the URL key. |
| Start discovery in another store, then register | After two scans discovery owned the root. Task `22fdd0f6-ffd9-41a3-b814-c3a16061056d` saved the URL and returned the correct entity. The provider key remained. A separate repeat `bae787be-94fc-4874-ad3d-8fe31e46b363` failed with HTTP 409. |
| Refresh both stores | API PR 1 changed the description and `$text: ./specification.yaml` target content. Both stores finalized “Stockqual ribbon color API” with the exact new file bytes and reciprocal API/System relations. |
| Recover an empty store | Discovery alone rebuilt the updated API, System and all seven Templates in two scans. Only the internal bootstrap row existed in the location store. |
| Remove the explicit API location in both stores | Registration-first briefly lost the root, then discovery supplied it (API UID prefix `2d9c7e66` → `9bbb600a`). Discovery-first retained UID prefix `8acbe233`. Both returned the updated contents and relations. |
| Static root overlap | `ConfigLocationProvider` retained the template URL with recurring warnings. Dropping just the static URL and restarting the same store recovered all seven through unchanged discovery within two scans. |
| Retire | Removed saved and static roots, retired the repositories and observed empty scans and processing. All six stores including publisher diagnostics ended with zero entities, refresh rows and source references, only bootstrap. Removed the nine repositories, bot, organization and temporary pod. The shared portal stayed on its original deployment. |

The API root was `https://gitea.apps.cluster.lab.nusun.us/cfstockq/stockqual-ribbon-api/src/branch/main/catalog-info.yaml`,
generated Location `location:default/generated-c08e9ce538ea3dc82b78356847711582dc1bdd3b`.
Both orders returned `api:default/ribbon` partOf `system:default/stockqual` and
the reverse hasPart. Main advanced from `84ac4f7b946b2b2080703f08e1e063326961dd21`
via head `62071e283dee3f875bf66bc888e928f1282deac6` to
`23041755e24db0e278fb356426bb679157ef7cc6`. Specification SHA-256
`e2a572eba069f8430b5621456b51bcf83c63d67390a00c2a6093cb58b1e02b25`.

GitHub's explicit `/tree/` and discovered `/blob/` URLs produced different
roots. Its static and discovered `/blob/` URLs collided. Gitea used one
`/src/branch/` URL for both paths. In each case evaluate the finalized
logical identity and content. A saved URL alone does not prove ownership.

## Independent publisher check

Missing configured team `missing-publisher` caused System task
`61f68a77-205d-4cc1-a750-d267b5e7681f` to fail after the initial push and
normal grants, leaving zero branch protections. With
`0.2.19-rhdh.1.10.1.11.qual.2340d1c` loaded, task
`2cba971c-d051-4461-9f87-1a0de598bfc9` still failed but main was protected,
push disabled, team allowlist empty. System `880f710e-b588-46a1-b26e-5245e57a3a83`
with the real team completed with only `gitops-publishers` allowed. The new
set also recovered the updated API and completed discovery-first registration
`a719f8ff-ee76-4d1a-9bb4-e982c2636774`. Two regression tests cover missing
team and partial attachment followed by HTTP 403. Clean replay passed 91
Scaffolder and 15 compatibility tests and reproduced all three archive hashes.
The paired application delivery and promotion evidence remains specific to
its original packages.
