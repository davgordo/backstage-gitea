'use strict';

const { createBackendModule, coreServices } = require('@backstage/backend-plugin-api');
const { catalogProcessingExtensionPoint } = require('@backstage/plugin-catalog-node');
const { GiteaEntityProvider } = require('./index.cjs.js');
const { withLocationKeys } = require('./locationKeys.cjs');

exports.GiteaEntityProvider = GiteaEntityProvider;
exports.default = createBackendModule({
  pluginId: 'catalog',
  moduleId: 'gitea',
  register(reg) {
    reg.registerInit({
      deps: {
        catalog: catalogProcessingExtensionPoint,
        config: coreServices.rootConfig,
        logger: coreServices.logger,
        scheduler: coreServices.scheduler,
      },
      async init({ catalog, config, logger, scheduler }) {
        const providers = GiteaEntityProvider.fromConfig(config, { logger, scheduler });
        catalog.addEntityProvider(providers.map(withLocationKeys));
      },
    });
  },
});
