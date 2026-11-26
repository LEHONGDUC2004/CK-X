// Run: npm test (inside the facilitator image, where dependencies are installed)
// The spec string is parsed field by field by jumphost/scripts/prepare-exam-env.sh,
// so the field order checked here is a contract with that script.
const test = require('node:test');
const assert = require('node:assert');
const { buildClusterSpec } = require('../src/services/jumphostService');
const cka004 = require('../assets/exams/cka/004/config.json');

test('legacy k3d spec is unchanged', () => {
  assert.strictEqual(buildClusterSpec({}), '');
  assert.strictEqual(buildClusterSpec({ clusters: [{ name: 'c1' }] }), 'c1:0');
  assert.strictEqual(
    buildClusterSpec({ clusters: [{ name: 'c1', workerNodes: 1 }], servers: [{ name: 'ckad9988', cluster: 'c1' }] }),
    'c1:1:ckad9988');
});

test('kind spec: name:workers:server:provider:version:cni', () => {
  // String the shell side was verified against end to end
  assert.strictEqual(buildClusterSpec(cka004),
    'cluster1:2:ckad9999:kind:v1.35.8:default,cluster2:1:ckad9988:kind:v1.35.8:default,cluster3:1:ckad9977:kind:v1.35.8:none');
  assert.strictEqual(buildClusterSpec({ clusters: [{ name: 'c1', provider: 'kind' }] }), 'c1:0:ckad9999:kind:-:default');
});

test('unsafe values never reach the shell', () => {
  assert.strictEqual(
    buildClusterSpec({ clusters: [{ name: 'c1', provider: 'kind', version: 'v1;rm -rf /', cni: '$(id)' }] }),
    'c1:0:ckad9999:kind:-:default');
  assert.strictEqual(buildClusterSpec({ clusters: [{ name: 'c1', provider: 'kind x' }] }), 'c1:0');
});
