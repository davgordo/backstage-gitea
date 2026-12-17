# Dual-provider qualification on 17 December 2026

This historical pair used adapted discovery `.2.qual.273d90d` and Scaffolder `.10.qual.65c297e` on Gitea. See the [stock catalog follow-up](stock-discovery.md) for the separate package decision.

## Reproduction boundary

The [candidate templates](https://github.com/contract-first-idp/software-templates/pull/73)
at `b63ae5f14c2ab9b34c44b60b5f29da858f4d9049` and
[charts](https://github.com/contract-first-idp/developer-charts/pull/34)
at `cbd0e6b53d47fa10d580b18736bc2e012a0f4c6c` were mirrored without edits.
Git trees were `3e3547b40a0f615bbe10bcc761aba078ed909b7d` and
`7be3ccfa572d9dc41d25c8bc8533d71aa81adce7`. All seven GitHub Template specs
matched source including the original GitHub actions. Gitea loaded the
[three verified packages](https://github.com/davgordo/backstage-gitea/blob/42c0e3e39ae54c1b77e621fee66ce263f9e9ce61/rhdh-packaging/catalog/qualification-plugins.yaml) via RHDH dynamic
feature discovery. Only its processor adapted the templates. Shared skeleton
tree `36da933a88a386111c746b56c21533989288a560` was identical.

The controlled backends used RHDH 1.10.8, runtime image
`sha256:08ee701f88fcc30117219d7c477cc64c13df4c1764c956956e57593ce8164a6e`,
separate SQLite databases, Roadie utilities and real installation endpoints.
The native backend loaded GitHub Scaffolder 0.9.7 without the Gitea modules.
The disposable registration probes used catalog:register only. Existing
team, endpoint, cluster and publisher setup remains an operator prerequisite.
The cluster used scoped manual Registry and Microcks client provisioning
and a namespaced openshift-client Task with an available CLI image.
Fixture PRs were inspected and integrated by the operator. These tests
do not establish fresh-cluster installation, a shared portal upgrade or
Tack mission performance.

## Installation and catalog

- A full installation token confirmed the GitHub App originally granted only metadata and contents read. The earlier token was further narrowed to the template repository. After the owner change, a fresh token was obtained using the same App key and installation. Use Administration write for repository creation, team assignment and protection, Contents write for Git, Pull requests write, Webhooks write, Metadata read and organization Members read. Pre-create the three teams. Organization administration and team creation were unnecessary.
- Domain 723493b9 succeeded with a skipped viewer grant. The team was created 17 seconds after the repository. The operator restored pull access. The fresh Domain task 0d68a718 produced all three team grants without intervention. Check the grants even when the native action reports success.
- Registration 0fefae25 imported the pinned GitHub root outside discovery. Native System bd6a9c24, API a462221a, Resource 4326fce6 and Component c379245d registered the generated descriptors. Resource wiring stopped at the inspected PR. API description and relative specification refreshed together under UID 3221a953-9bd0-4d2a-86d9-1bfbcf6b0e8c.
- A clean GitHub provider store with only a bootstrap row recovered the tenant descriptors on main. Discovery uses /blob/ roots and explicit registration /tree/ roots. Both arrival orders finalized the entity. Discovery-first registration saved a row and repeat returned 409. A shared static /blob/ target and discovery emitted conflict warnings. Excluding the static target from discovery eliminated them. Removing the two explicit URLs left discovery in control and the entities reappeared with new UIDs. Reference entities by kind, namespace and name.
- A missing GitHub descriptor caused task 6a491d56 to return 400 with the URL saved. Repeat b74f4ed4 returned 409. Adding the file at 23808ac1 restored the Resource. Inspect saved locations before any retry.
- Gitea Domain 34361745, System f9080bc6, API b7ae197c and Component 9a4f5a28 used the packages above. A configured test publisher advanced protected System main. Contributor push and publisher Domain push were denied. This made the original System PR stale. Updating its branch and checking its one-file diff restored eligibility. The earlier [Resource, ownership, recovery and removal checks](https://github.com/davgordo/backstage-gitea/blob/42c0e3e39ae54c1b77e621fee66ce263f9e9ce61/rhdh-packaging/catalog/qualification.md) used the same catalog code. The only subsequent execution change was opt-in publication of scoped protected push teams.

## Delivery receipts

Each System consumed the candidate chart commit across all six reconciled
Applications. Author the specification before merging its System wiring.
The initial listener may not exist for the authoring push. Both fixtures
recorded early failures before the initial GitOps publication. Real main
and release deliveries below were observed after listener readiness.

| Evidence | Native GitHub | Gitea with the delivery packages |
| --- | --- | --- |
| Contract main | d380c7a1, then 0189ac907e48ad86db1b8150677192ab2c67991c | 8e11ef6c4893b5eff3cd363db55d859080ea15c1 |
| Publication | Initial ribbon-api-initial-9w2kj. Update push 3860156007653048320 ran ribbon-api-7qzlz. Tag push 3860156162523537408 ran ribbon-api-nwmv9 | Initial ribbon-api-initial-hc6qn. Tag push 1307 and create 1308 led to one ribbon-api-nlhdl |
| SHA-256 of reviewed spec, commit version and v1.0.0 | 752ecd751419ec7cf967156fb9ec87fa276f001e137d8262058da661724745d5 | fa985e95da2ae206f3e4ad4ba54cfd37960c10f8b76f95ca8f57a2667b3dd661 |
| Generated Component starter | knot-run-6ktqt, blue | knot-run-92tzp, blue |
| Implementation main | 60166df6d0b8597ae660de4324851b2951c02d35 | 4fabe76407e98512bb79de82395227735d3fa2b3 |
| Main push and build | 3860157160371519488, knot-qvh6v | 1313, knot-4sqhl |
| Tag v1.0.0 | 3860157890784403456, knot-g9pmc | 1314 and 1315, knot-l9h5l |
| Activation, promotion task and System merge | 1fd8c040, 95a2e9d7, a36dae4fdd26d67418635ac2dde4713e85e91c85 | 6c4843c9, 225419d1, 2c286b682373f385d4904c0d80473245fca8d58b |
| Copy | promote-image-run-9qbqt | promote-image-run-7h8jk |
| Build, copy source, destination and ready pod digest | sha256:17b5a607dd875a1e6f6c01bc0630a6256f6145bfbe2c4fc24d7a96637d0b5587 | sha256:c4e8b0227519b54ce4f0986df2dc3fbe9713a435a2426dd85313f59ee2837a44 |

Both generated Maven builds selected v1.0.0. On both development Routes
GET /ribbons returned HTTP 200 blue before the application PR and HTTP 200
green after it. Both promotion PRs changed only the test release file.
The test deployments requested their destination registry tag. Early pulls
failed before the copy completed and recovered without repair. Both test
Routes then returned HTTP 200 green. The container runtime reported a
cached development repository name with the correct digest. Each observed
tag ran one release pipeline. No webhook redelivery guarantee is implied.
The separate [portal upgrade](https://github.com/nusun-lab/platform-components/pull/79)
is staged only.

## Retirement

The fixture Domains were deleted through Argo finalizers, after preserving
Git histories and workload evidence. Both namespaces per System, temporary
publisher clients, publication records and image organizations were retired.
The two Resource-only checks stopped at review. The earlier Gitea Resource
test and this GitHub Resource test did not provision a database.
After unregistering saved roots, dropping the static target and retiring
the fixture repositories, the Gitea catalog, native GitHub catalog and
GitHub recovery catalog each had zero entities, refresh rows and source
references. Each retained only its internal bootstrap location.
