# Upstream platform-components follow-up

The [v1.1.0 bootstrap](https://github.com/contract-first-idp/platform-components/blob/ca3521bfb10b8963f5e80f02720dbd16b457a1a4/bootstrap/catalog-info.template.yaml)
selects templates v1.0.0 and charts v1.0.3. Merging the two candidate PRs
alone leaves that selection unchanged.

1. After the [chart](https://github.com/contract-first-idp/developer-charts/pull/34)
   and [template](https://github.com/contract-first-idp/software-templates/pull/73)
   tags exist, update `bootstrap/catalog-info.template.yaml` and
   `test/fixtures/catalog-info.yaml` together. Set the revision and version
   under `spec.platform.dependencies.softwareTemplates`,
   `spec.platform.dependencies.developerCharts` and `spec.platform.charts`
   to `v1.1.0` and `1.1.0` respectively. Check installation examples and
   refresh the generated target, template Location and GitOps references.
2. Keep the GitHub workshop defaults. Check the App installation and existing
   organization teams, platform admission PR access, publisher clients and a
   pullable `openshift-client` Task. Set `build.deploymentUpdate.clientTaskNamespace`
   only if the default Task cannot run. Repeat release compatibility checks
   against the rendered target and verify the actual selected revisions.
3. Document Gitea as a separate installation option. Set the tenant SCM host
   and provider, the configuration repository and permitted Git sources.
   Install the [three modules](../dynamic-plugins.yaml), configure discovery
   coverage and verify push and tag events. Keep site-specific teams, signing,
   credentials and trusted endpoints in installation configuration.

The isolated provider runs supplied their own admission targets and publisher
clients. A fresh workshop installation and the lab portal rollout remain
separate checks. Neither requires changing upstream discovery.
