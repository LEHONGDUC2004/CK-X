// Run: npm test (inside the facilitator image, where dependencies are installed)
process.env.TRACK_METRICS = 'false'; // no metric server calls from the tests

const test = require('node:test');
const assert = require('node:assert');
const sshService = require('../src/services/sshService');
const redisClient = require('../src/utils/redisClient');
const jumphostService = require('../src/services/jumphostService');
const { reportDirName, saveExamReport, answerSections, renderReport } = require('../src/services/reportService');

const START = Date.UTC(2026, 10, 23, 5, 52, 44);
const examInfo = {
  name: 'CKAD Lab',
  examDurationInMinutes: 120,
  events: { examStartTime: START, examEndTime: START + 119 * 60000 },
  config: {
    lab: 'ckad-001',
    servers: [{ name: 'ckad9999', cluster: 'cluster1' }, { name: 'ckad9988', cluster: 'cluster2' }],
  },
};
const questions = [
  { id: '1', namespace: 'dev', machineHostname: 'ckad9999', question: 'Create a pod', concepts: ['pods'] },
  { id: '2', namespace: 'web', machineHostname: 'ckad9988', question: 'Create a service\nof type ClusterIP', concepts: ['services', 'pods'] },
];
const result = {
  totalScore: 3, totalPossibleScore: 6, percentageScore: 50, completedAt: '2026-11-23T07:52:08.590Z',
  evaluationResults: [
    { id: '1', namespace: 'dev', concepts: ['pods'], verificationResults: [
      { id: '1', description: 'Pod exists', validAnswer: true, weightage: 2, score: 2, output: 'OK' }] },
    { id: '2', namespace: 'web', concepts: ['services', 'pods'], verificationResults: [
      { id: '2', description: 'Service type', validAnswer: false, weightage: 3, score: 0, output: 'ERR: type=NodePort' },
      { id: '1', description: 'Service exists', validAnswer: true, weightage: 1, score: 1, output: 'OK' }] },
  ],
};
const answers = '# Answers\n\n## Question 1: Pod\n\nkubectl run p\n\n## Q2 — Service\n\nkubectl expose deploy web --port 80\n';

test('report folder name sorts by start time and is shell safe', () => {
  assert.strictEqual(reportDirName('3bc1b260-1a47-487d', examInfo), '2026-11-23_0552Z_ckad-001_3bc1b260');
  assert.match(reportDirName('x', { config: { lab: 'a b;rm -rf' } }), /^\d{4}-\d\d-\d\d_\d{4}Z_a-b-rm--rf_x$/);
  assert.doesNotThrow(() => reportDirName('x', { events: { examStartTime: 'not a date' } }));
});

test('answer sections are split on "Question N" and "QN" headings', () => {
  const s = answerSections(answers);
  assert.strictEqual(s['1'], 'kubectl run p');
  assert.strictEqual(s['2'], 'kubectl expose deploy web --port 80');
  assert.deepStrictEqual(answerSections(''), {});
});

test('report shows the score, weak areas and what failed checks printed', () => {
  const md = renderReport({ examId: '3bc1b260-1a47', examInfo, result, questions, answers });
  assert.match(md, /\*\*Score: 3 \/ 6 \(50%\)\*\*/);
  assert.match(md, /after 1h 59m of the 120 min allowed/);
  assert.match(md, /\| services \| 3 of 4 \| Q2 \|/);
  assert.match(md, /\| pods \| 3 of 6 \| Q2 \|/);
  assert.match(md, /\| Q1 \| ✅ 2\/2 \| ckad9999 \| dev \|/);
  assert.match(md, /\| Q2 \| ⚠️ 1\/4 \| ckad9988 \| web \|/);
  assert.doesNotMatch(md, /### Q1:/, 'a question with full marks is not in the review');
  assert.match(md, /### Q2: 1\/4 · ckad9988 · namespace `web`/);
  assert.match(md, /> Create a service\n> of type ClusterIP/);
  assert.match(md, /❌ Service type \(0\/3\)\n\n {2}```text\n {2}ERR: type=NodePort\n {2}```/);
  assert.ok(md.indexOf('Service exists') < md.indexOf('Service type'), 'checks are listed by id');
  assert.match(md, /`clusters\/cluster2\/namespaces\/web\.yaml`, commands and files in `servers\/ckad9988\/`/);
  assert.match(md, /<summary>Reference answer<\/summary>\n\nkubectl expose deploy web --port 80\n/);
  assert.match(md, /exam-reports\/2026-11-23_0552Z_ckad-001_3bc1b260/);
});

test('report of an ungraded session says so', () => {
  const md = renderReport({ examId: 'abc', examInfo: {}, result: null });
  assert.match(md, /Not graded/);
  assert.match(md, /## What is in this folder/);
});

test('saving runs the collector on every server, exam id on the first only', async (t) => {
  const calls = [];
  t.mock.method(redisClient, 'getExamInfo', async () => ({
    ...examInfo,
    config: { ...examInfo.config, servers: [...examInfo.config.servers, { name: 'bad;host', cluster: 'x' }] },
  }));
  t.mock.method(sshService, 'executeCommand', async (cmd, host) => {
    calls.push([cmd, host]);
    if (host === 'ckad9988') throw new Error('unreachable');
    return { exitCode: 0, stdout: '', stderr: '' };
  });
  const dir = await saveExamReport('3bc1b260-1a47-487d');
  assert.strictEqual(dir, '/exam-reports/2026-11-23_0552Z_ckad-001_3bc1b260');
  assert.deepStrictEqual(calls, [
    [`timeout 300 collect-exam-report ${dir} 3bc1b260-1a47-487d`, 'ckad9999'],
    [`timeout 300 collect-exam-report ${dir}`, 'ckad9988'],
  ]);
});

test('single-server exams use the default jumphost; unsafe exam ids never reach the shell', async (t) => {
  const calls = [];
  t.mock.method(redisClient, 'getExamInfo', async () => ({ config: { lab: 'cka-001' } }));
  t.mock.method(sshService, 'executeCommand', async (cmd, host) => { calls.push([cmd, host]); return { exitCode: 0 }; });
  assert.strictEqual(await saveExamReport('abc;reboot'), null);
  assert.strictEqual(calls.length, 0);
  await saveExamReport('abc');
  assert.strictEqual(calls.length, 1);
  assert.strictEqual(calls[0][1], undefined);
});

test('grading keeps what each check printed', async (t) => {
  t.mock.method(redisClient, 'persistExamResult', async () => 'OK');
  t.mock.method(redisClient, 'updateExamStatus', async () => 'OK');
  t.mock.method(sshService, 'executeCommand', async () => ({ exitCode: 1, stdout: 'ERR: replicas=3\n', stderr: '' }));
  const r = await jumphostService.evaluateExamOnJumphost('id', [{
    id: '1', verification: [{ id: '1', description: 'replicas', verificationScriptFile: 'q1.sh', weightage: 2 }],
  }]);
  assert.deepStrictEqual(r.data.evaluationResults[0].verificationResults[0],
    { id: '1', description: 'replicas', validAnswer: false, weightage: 2, score: 0, output: 'ERR: replicas=3' });
});
