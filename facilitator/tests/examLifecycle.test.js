// Run: npm test (inside the facilitator image, where dependencies are installed)
process.env.TRACK_METRICS = 'false'; // never call the metric server from tests
const test = require('node:test');
const assert = require('node:assert');
const redisClient = require('../src/utils/redisClient');
const sshService = require('../src/services/sshService');
const remoteDesktopService = require('../src/services/remoteDesktopService');
const jumphostService = require('../src/services/jumphostService');
const reportService = require('../src/services/reportService');
const examService = require('../src/services/examService');

function trackStatus(t) {
  const statuses = [];
  t.mock.method(redisClient, 'persistExamStatus', async (_id, s) => { statuses.push(s); });
  return statuses;
}

test('a setup script that fails twice stops the lab with PREPARATION_FAILED', async (t) => {
  const statuses = trackStatus(t);
  t.mock.method(remoteDesktopService, 'restartVncSession', async () => {});
  const calls = [];
  t.mock.method(sshService, 'executeCommand', async (cmd) => {
    calls.push(cmd);
    return { exitCode: cmd.includes('q2_setup.sh') ? 1 : 0, stdout: '', stderr: 'boom' };
  });
  const config = { clusters: [{ name: 'c1' }], servers: [{ name: 'ckad9999', cluster: 'c1' }] };
  const r = await jumphostService.setupExamEnvironment('e1', 1, config, [{ id: '1' }, { id: '2' }]);

  assert.strictEqual(r.success, false);
  assert.match(r.error, /question\(s\) 2$/);
  assert.strictEqual(statuses.at(-1), 'PREPARATION_FAILED');
  assert.strictEqual(calls.filter((c) => c.includes('q2_setup.sh')).length, 2, 'failed setup is retried once');
  assert.ok(!calls.some((c) => c.includes('|| true')), 'a failing setup must not be hidden');
});

test('all setups passing ends READY', async (t) => {
  const statuses = trackStatus(t);
  t.mock.method(remoteDesktopService, 'restartVncSession', async () => {});
  t.mock.method(sshService, 'executeCommand', async () => ({ exitCode: 0, stdout: '', stderr: '' }));
  const config = { clusters: [{ name: 'c1' }], servers: [{ name: 'ckad9999', cluster: 'c1' }] };
  const r = await jumphostService.setupExamEnvironment('e1', 1, config, [{ id: '1' }]);
  assert.strictEqual(r.success, true);
  assert.strictEqual(statuses.at(-1), 'READY');
});

test('terminating an exam that is not the running one changes nothing', async (t) => {
  t.mock.method(redisClient, 'getCurrentExamId', async () => 'running');
  const cleanup = t.mock.method(jumphostService, 'cleanupExamEnvironment', async () => ({ success: true }));
  const save = t.mock.method(reportService, 'saveExamReport', async () => null);
  const del = t.mock.method(redisClient, 'deleteCurrentExamId', async () => 1);

  const r = await examService.endExam('old-tab');

  assert.strictEqual(r.success, false);
  assert.strictEqual(r.error, 'Not the current exam');
  assert.strictEqual(cleanup.mock.callCount(), 0);
  assert.strictEqual(save.mock.callCount(), 0);
  assert.strictEqual(del.mock.callCount(), 0);
});

test('terminating the running exam cleans it up', async (t) => {
  t.mock.method(redisClient, 'getCurrentExamId', async () => 'running');
  const cleanup = t.mock.method(jumphostService, 'cleanupExamEnvironment', async () => ({ success: true }));
  t.mock.method(reportService, 'saveExamReport', async () => null);
  t.mock.method(redisClient, 'deleteCurrentExamId', async () => 1);
  t.mock.method(redisClient, 'deleteAllExamData', async () => 1);

  const r = await examService.endExam('running');

  assert.strictEqual(r.success, true);
  assert.strictEqual(cleanup.mock.callCount(), 1);
});
