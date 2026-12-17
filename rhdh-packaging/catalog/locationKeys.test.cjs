'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { withLocationKeys } = require('./locationKeys.cjs');

test('URL keys preserve the provider, branch, path, and empty removal snapshot', async () => {
  const received = [];
  const name = 'gitea-provider:example';
  const urls = ['main', 'other'].map(branch =>
    `https://git.example.org/org/repo/src/branch/${branch}/catalog-info.yaml`);
  const entities = urls.map(target => ({
    locationKey: name, entity: { kind: 'Location', spec: { type: 'url', target } },
  }));
  const provider = withLocationKeys({
    getProviderName: () => name,
    async connect(connection) {
      await connection.applyMutation({ type: 'full', entities });
      await connection.applyMutation({ type: 'full', entities: [] });
    },
  });
  assert.equal(provider.getProviderName(), name);
  await provider.connect({ applyMutation: m => received.push(m) });
  assert.deepEqual(received[0].entities.map(x => x.locationKey), urls.map(x => 'url:' + x));
  assert.equal(entities[0].locationKey, name);
  assert.equal(received[0].entities[1].entity, entities[1].entity);
  assert.deepEqual(received[1], { type: 'full', entities: [] });
});

test('an unexpected upstream shape cannot silently prune valid locations', () => {
  for (const mutation of [{type: 'delta'}, {type: 'full', entities: [{entity: {kind:'Component'}}]}]) {
    const provider = withLocationKeys({ connect: conn => conn.applyMutation(mutation) });
    assert.throws(() => provider.connect({ applyMutation: assert.fail }), /Expected/);
  }
});
