// Run: npm test (inside the facilitator image, where dependencies are installed)
process.env.TRACK_METRICS = 'false'; // no metric server calls from the tests

const test = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const sshService = require('../src/services/sshService');
const redisClient = require('../src/utils/redisClient');
const jumphostService = require('../src/services/jumphostService');
const { reportDirName, saveExamReport, answerSections, renderReport, examScores } = require('../src/services/reportService');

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

test('report shows the first grading once questions were graded again', () => {
  const firstGrading = { totalScore: 1, totalPossibleScore: 6, percentageScore: 17, completedAt: result.completedAt };
  const again = renderReport({ examId: 'abc', examInfo, result: { ...result, firstGrading }, questions, answers });
  assert.match(again, /First grading: 1 \/ 6 \(17%\), 2026-11-23 07:52 UTC/);
  assert.doesNotMatch(renderReport({ examId: 'abc', examInfo, result, questions, answers }), /First grading/);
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

test('exam scores: first attempt and retakes per exam, only as graded at End Exam', async (t) => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'reports-'));
  t.after(() => fs.rmSync(dir, { recursive: true }));
  const save = (day, lab, files, started = true) => {
    const folder = path.join(dir, `2026-12-${day}_${lab}`);
    fs.mkdirSync(folder);
    const info = { name: `${lab} on ${day}`, config: { lab }, events: started ? { examStartTime: Date.UTC(2026, 11, day) } : {} };
    for (const [file, json] of Object.entries({ 'exam.json': { id: `${lab}-${day}`, info }, ...files })) {
      fs.writeFileSync(path.join(folder, file), JSON.stringify(json));
    }
  };
  const grade = (totalScore, totalPossibleScore) => ({ totalScore, totalPossibleScore, percentageScore: Math.round((totalScore / totalPossibleScore) * 100) });
  // corrected in Review Mode and graded again: only `atEnd` counts
  const corrected = (atEnd) => ({ 'result.json': { data: { ...grade(atEnd.totalPossibleScore, atEnd.totalPossibleScore), firstGrading: atEnd } } });

  save(1, 'lab-a', { 'result.json': { data: grade(10, 10) } }, false); // a test run through the API
  save(2, 'lab-a', corrected(grade(6, 10)));
  save(3, 'lab-a', corrected(grade(8, 10))); // retake
  save(4, 'lab-a', { 'result.json': { data: grade(9, 10) } }); // second retake, never graded again
  save(5, 'lab-a', { 'result.json': { data: grade(5, 20) } }); // rewritten lab: another total
  save(6, 'lab-b', { 'questions.json': { questions: [{ verification: [{ weightage: 3 }, { weightage: '1' }] }] } }); // not graded
  save(7, 'lab-b', { 'result.json': { data: grade(4, 4) }, 'result-first-grading.json': { data: grade(1, 4) } });
  fs.mkdirSync(path.join(dir, 'no-exam-json'));
  fs.mkdirSync(path.join(dir, 'no-info'));
  fs.writeFileSync(path.join(dir, 'no-info', 'exam.json'), '{"id":"x","info":null}');

  const open = { info: { name: 'lab-c now', config: { lab: 'lab-c' }, events: { examStartTime: Date.UTC(2026, 11, 8) } }, result: null };
  t.mock.method(redisClient, 'getCurrentExamId', async () => 'open');
  t.mock.method(redisClient, 'getExamInfo', async () => open.info);
  t.mock.method(redisClient, 'getExamResult', async () => open.result);
  const rows = async () => (await examScores(dir)).map((e) => [e.name, e.percentageScore, e.openedBefore, e.retakes.map((r) => r.percentageScore)]);

  const saved = [
    ['lab-b on 7', 25, true, []],
    ['lab-a on 5', 25, false, []],
    ['lab-a on 2', 60, false, [80, 90]],
  ];
  assert.deepStrictEqual(await rows(), saved, 'the open exam is not graded yet');
  open.result = { ...grade(10, 10), firstGrading: grade(7, 10) };
  assert.deepStrictEqual(await rows(), [['lab-c now', 70, false, []], ...saved]);
  open.info = { ...open.info, config: { lab: 'lab-a' } };
  assert.deepStrictEqual((await rows()).at(-1), ['lab-a on 2', 60, false, [80, 90, 70]], 'a retake shows as soon as it is graded');

  const [, , first] = await examScores(dir);
  assert.deepStrictEqual([first.startedAt, first.totalScore, first.totalPossibleScore], [Date.UTC(2026, 11, 2), 6, 10]);
  assert.strictEqual(first.retakes[0].startedAt, Date.UTC(2026, 11, 3));
  assert.strictEqual((await examScores(path.join(dir, 'missing'))).length, 1, 'no saved session yet');
});
