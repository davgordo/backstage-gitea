'use strict';

const { stringifyLocationRef } = require('@backstage/catalog-model');

// The pinned upstream provider emits a full snapshot of URL Locations.
// Keep the provider identity for scheduling and pruning. Only the conflict
// key should be shared with the location store for the exact same URL.
function withLocationKeys(provider) {
  return {
    getProviderName: () => provider.getProviderName(),
    connect: connection => provider.connect({
      refresh: options => connection.refresh(options),
      applyMutation(mutation) {
        if (mutation.type !== 'full') {
          throw new Error('Expected a full Gitea location snapshot');
        }
        const entities = mutation.entities.map(item => {
          const { kind, spec } = item.entity;
          if (kind !== 'Location' || spec?.type !== 'url' ||
              typeof spec.target !== 'string' || !spec.target) {
            throw new Error('Expected a Gitea URL Location');
          }
          return { ...item, locationKey: stringifyLocationRef(spec) };
        });
        return connection.applyMutation({ ...mutation, entities });
      },
    }),
  };
}

module.exports = { withLocationKeys };
