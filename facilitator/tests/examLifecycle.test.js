// Run: npm test (inside the facilitator image, where dependencies are installed)
process.env.TRACK_METRICS = 'false'; // never call the metric server from tests
const test = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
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

const twoServers = {
  lowScore: 67,
  clusters: [{ name: 'c1' }, { name: 'c2' }],
  servers: [{ name: 'ckad9999', cluster: 'c1' }, { name: 'ckad9988', cluster: 'c2' }]
};

test('setups of different servers run side by side, those of one server in order', async (t) => {
  trackStatus(t);
  t.mock.method(remoteDesktopService, 'restartVncSession', async () => {});
  const log = [];
  t.mock.method(sshService, 'executeCommand', async (cmd) => {
    const q = (cmd.match(/q(\d+)_setup/) || [])[1];
    if (q) {
      log.push(`start ${q}`);
      await new Promise((r) => setTimeout(r, q === '1' ? 50 : 5));
      log.push(`end ${q}`);
    }
    return { exitCode: 0, stdout: '', stderr: '' };
  });
  const r = await jumphostService.setupExamEnvironment('e1', 1, twoServers, [
    { id: '1', machineHostname: 'ckad9999' }, { id: '2', machineHostname: 'ckad9988' }, { id: '3', machineHostname: 'ckad9999' }]);
  assert.strictEqual(r.success, true);
  assert.ok(log.indexOf('end 2') < log.indexOf('end 1'), 'the other server does not wait');
  assert.ok(log.indexOf('start 3') > log.indexOf('end 1'), 'same server keeps the order');
});

test('grading keeps the question order and ranks against the pass mark of the lab', async (t) => {
  t.mock.method(redisClient, 'persistExamResult', async () => {});
  t.mock.method(redisClient, 'updateExamStatus', async () => {});
  t.mock.method(sshService, 'executeCommand', async (cmd) => {
    if (cmd.includes('q1_')) await new Promise((r) => setTimeout(r, 30));
    return { exitCode: cmd.includes('q3_') ? 1 : 0, stdout: '', stderr: '' };
  });
  const q = (id, host, weightage) => ({ id, machineHostname: host, verification: [{ id: '1', verificationScriptFile: `q${id}_s1.sh`, weightage }] });
  const { data } = await jumphostService.evaluateExamOnJumphost('e1', [q('1', 'ckad9999', 33), q('2', 'ckad9988', 33), q('3', 'ckad9988', 34)], twoServers);
  assert.deepStrictEqual(data.evaluationResults.map((e) => e.id), ['1', '2', '3']);
  assert.strictEqual(data.percentageScore, 66);
  assert.strictEqual(data.passMark, 67);
  assert.strictEqual(data.rank, 'low', '66% is not a pass when the lab needs 67%');
});

/** A finished, not yet graded exam of two questions (5 points each); checks named in `failing` fail */
function finishedExam(t) {
  const lab = fs.mkdtempSync(path.join(os.tmpdir(), 'lab-'));
  t.after(() => fs.rmSync(lab, { recursive: true }));
  const q = (id) => ({ id, verification: [{ id: '1', verificationScriptFile: `q${id}_s1.sh`, weightage: 5 }] });
  fs.writeFileSync(path.join(lab, 'config.json'), '{}');
  fs.writeFileSync(path.join(lab, 'assessment.json'), JSON.stringify({ questions: [q('1'), q('2')] }));

  const redis = { status: 'READY', result: null };
  t.mock.method(redisClient, 'getExamInfo', async () => ({ assetPath: path.relative(process.cwd(), lab), config: {} }));
  t.mock.method(redisClient, 'getExamStatus', async () => redis.status);
  t.mock.method(redisClient, 'getExamResult', async () => redis.result);
  t.mock.method(redisClient, 'updateExamStatus', async (_id, s) => { redis.status = s; });
  t.mock.method(redisClient, 'persistExamResult', async (_id, r) => { redis.result = JSON.parse(JSON.stringify(r)); });

  const failing = new Set();
  const checks = [];
  t.mock.method(sshService, 'executeCommand', async (cmd) => {
    const check = cmd.match(/q\d+_s\d+/)[0];
    checks.push(check);
    return { exitCode: failing.has(check) ? 1 : 0, stdout: '', stderr: '' };
  });
  const gradeAll = async () => {
    await examService.evaluateExam('e1', {});
    while (redis.status === 'EVALUATING') await new Promise(setImmediate);
  };
  return { redis, failing, checks, gradeAll };
}

test('grading one question again runs only its checks, updates the total and keeps the first grading', async (t) => {
  const { redis, failing, checks, gradeAll } = finishedExam(t);
  failing.add('q1_s1');
  await gradeAll();
  const first = redis.result;
  assert.strictEqual(first.totalScore, 5);
  assert.ok(!('firstGrading' in first));

  failing.clear();
  checks.length = 0;
  const { data } = await examService.evaluateExam('e1', { questionId: '1' });
  assert.deepStrictEqual(checks, ['q1_s1']);
  assert.deepStrictEqual([data.totalScore, data.totalPossibleScore, data.percentageScore], [10, 10, 100]);
  assert.deepStrictEqual(data.evaluationResults.map((e) => e.id), ['1', '2']);
  assert.strictEqual(redis.status, 'EVALUATED');
  assert.strictEqual(redis.result.totalScore, 10);
  assert.deepStrictEqual(redis.result.firstGrading, first);

  await examService.evaluateExam('e1', { questionId: '2' });
  assert.deepStrictEqual(redis.result.firstGrading, first, 'the very first grading, not the one before');

  await gradeAll();
  assert.strictEqual(redis.result.totalPossibleScore, 10, 'grading everything counts no question twice');
  assert.deepStrictEqual(redis.result.firstGrading, first);
});

test('one question is refused before the exam is graded, beside another grading and when unknown', async (t) => {
  const { redis, checks, gradeAll } = finishedExam(t);
  const refusal = async (questionId) => {
    const before = redis.status;
    const r = await examService.evaluateExam('e1', { questionId });
    assert.strictEqual(r.success, false);
    assert.strictEqual(redis.status, before, 'a refused grading leaves the status alone');
    return r.error;
  };
  assert.strictEqual(await refusal('1'), 'Cannot grade one question now');
  await gradeAll();
  checks.length = 0;
  await refusal('99');
  redis.status = 'EVALUATING';
  assert.strictEqual(await refusal('1'), 'Cannot grade one question now');
  assert.deepStrictEqual(checks, []);
});

test('two questions at the same moment: the second is refused, so neither result is lost', async (t) => {
  const { redis, failing, gradeAll } = finishedExam(t);
  failing.add('q1_s1').add('q2_s1');
  await gradeAll();
  failing.clear();

  const both = await Promise.all(['1', '2'].map((questionId) => examService.evaluateExam('e1', { questionId })));
  assert.deepStrictEqual(both.map((r) => r.success), [true, false]);
  assert.strictEqual(redis.result.totalScore, 5);

  await examService.evaluateExam('e1', { questionId: '2' });
  assert.strictEqual(redis.result.totalScore, 10, 'graded once the first one is done');
});
