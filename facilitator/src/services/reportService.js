/**
 * Exam Report Service
 *
 * Terminating a session deletes its clusters and resets every exam server. Just
 * before that, saveExamReport() keeps everything the session produced in the
 * host folder ./exam-reports/<start>_<lab>_<id>/, so weak spots can still be
 * studied afterwards: REPORT.md (renderReport), the grading with what every
 * check printed, the questions and reference answers, each cluster's state and
 * the candidate's shell history and files. The copying is done on the exam
 * servers by collect-exam-report (jumphost/scripts/collect-exam-report.sh).
 */

const fs = require('fs');
const path = require('path');
const logger = require('../utils/logger');
const redisClient = require('../utils/redisClient');
const sshService = require('./sshService');
const { resolveTarget } = require('./jumphostService');

// Only simple tokens may reach the shell command line.
const SAFE = /^[A-Za-z0-9._-]+$/;

/** Report folder name: <start date>_<HHMM>Z_<lab>_<exam id prefix> (UTC, sorts by date) */
function reportDirName(examId, examInfo = {}) {
  const started = new Date((examInfo.events && examInfo.events.examStartTime) || examInfo.createdAt || Date.now());
  const t = (isNaN(started) ? new Date() : started).toISOString();
  const lab = String((examInfo.config && examInfo.config.lab) || 'exam').replace(/[^A-Za-z0-9._-]/g, '-');
  return `${t.slice(0, 10)}_${t.slice(11, 13)}${t.slice(14, 16)}Z_${lab}_${String(examId).slice(0, 8)}`;
}

/**
 * Save the session to ./exam-reports before it is cleaned up. Every exam server
 * of the session saves its own cluster and files in parallel; the first one also
 * saves the exam itself from this service's API. Never throws.
 * @returns {Promise<string|null>} the report folder (as mounted on the servers)
 */
async function saveExamReport(examId) {
  try {
    if (!/^[A-Za-z0-9-]+$/.test(String(examId))) throw new Error(`unexpected exam id '${examId}'`);
    const examInfo = (await redisClient.getExamInfo(examId)) || {};
    const dir = `/exam-reports/${reportDirName(examId, examInfo)}`;
    const servers = ((examInfo.config && examInfo.config.servers) || [])
      .map((s) => s && s.name)
      .filter((name) => name && SAFE.test(name));
    const hosts = servers.length ? servers : [undefined]; // undefined: the default jumphost

    logger.info(`Saving exam ${examId} to .${dir} (host folder) from ${hosts.map((h) => h || 'jumphost').join(', ')}`);
    const runs = await Promise.all(hosts.map((host, i) => sshService
      .executeCommand(`timeout 300 collect-exam-report ${dir}${i === 0 ? ` ${examId}` : ''}`, host)
      .catch((error) => ({ exitCode: -1, stdout: '', stderr: error.message }))));
    runs.forEach((r, i) => logger.info(`collect-exam-report on ${hosts[i] || 'jumphost'}: exit ${r.exitCode}`, {
      stdout: r.stdout,
      stderr: r.stderr
    }));
    return dir;
  } catch (error) {
    logger.error(`Could not save the report of exam ${examId}`, { error: error.message });
    return null;
  }
}

/** Split answers.md into { "<question id>": "<its section>" } on "## Question N" / "## QN" headings */
function answerSections(answers) {
  const sections = {};
  let id = null;
  for (const line of String(answers || '').split('\n')) {
    const heading = line.match(/^#{1,4}\s*(?:question|q)\s*(\d+)\b/i);
    if (heading) {
      id = heading[1];
      sections[id] = [];
    } else if (id) {
      sections[id].push(line);
    }
  }
  return Object.fromEntries(Object.entries(sections).map(([k, lines]) => [k, lines.join('\n').trim()]));
}

const sum = (values) => values.reduce((a, b) => a + (Number(b) || 0), 0);
const fmtTime = (t) => `${new Date(t).toISOString().slice(0, 16).replace('T', ' ')} UTC`;
const fmtDuration = (ms) => {
  const m = Math.round(ms / 60000);
  return `${Math.floor(m / 60)}h ${String(m % 60).padStart(2, '0')}m`;
};
const quote = (text) => String(text || '').trim().split('\n').map((l) => `> ${l}`.trimEnd()).join('\n');

/**
 * REPORT.md: score, time used, points lost per concept, then every question that
 * lost points with what its failed checks printed and the reference answer.
 */
function renderReport({ examId, examInfo = {}, result, questions = [], answers = '' }) {
  const cfg = examInfo.config || {};
  const events = examInfo.events || {};
  const folder = reportDirName(examId, examInfo);
  const out = [`# Exam report: ${examInfo.name || cfg.lab || 'exam'}${cfg.lab ? ` (${cfg.lab})` : ''}`, ''];

  out.push(result
    ? `**Score: ${result.totalScore} / ${result.totalPossibleScore} (${result.percentageScore}%)**${result.passMark ? `, pass mark ${result.passMark}%` : ''}`
    : '**Not graded**: the session was terminated without End Exam, so there is no score.', '');
  out.push(`- Exam ID: \`${examId}\``);
  if (events.examStartTime) out.push(`- Started: ${fmtTime(events.examStartTime)}`);
  if (events.examEndTime) {
    const used = events.examStartTime ? `, after ${fmtDuration(events.examEndTime - events.examStartTime)}` : '';
    const allowed = used && examInfo.examDurationInMinutes ? ` of the ${examInfo.examDurationInMinutes} min allowed` : '';
    out.push(`- Ended: ${fmtTime(events.examEndTime)}${used}${allowed}`);
  }
  if (result && result.completedAt) out.push(`- Graded: ${fmtTime(result.completedAt)}`);
  if (result && result.firstGrading) {
    const first = result.firstGrading;
    out.push(`- First grading: ${first.totalScore} / ${first.totalPossibleScore} (${first.percentageScore}%), ${fmtTime(first.completedAt)}. The score above is the latest one.`);
  }
  if (result && result.outputsNote) out.push(`- Note: ${result.outputsNote}`);
  out.push('');

  const byId = Object.fromEntries(questions.map((q) => [String(q.id), q]));
  const answerOf = answerSections(answers);
  const rows = ((result && result.evaluationResults) || []).map((r) => {
    const q = byId[String(r.id)] || {};
    const checks = [...(r.verificationResults || [])].sort((a, b) => Number(a.id) - Number(b.id));
    const score = sum(checks.map((c) => c.score));
    const possible = sum(checks.map((c) => c.weightage));
    const target = resolveTarget(q, cfg);
    return {
      id: String(r.id),
      text: r.question || q.question,
      checks,
      score,
      possible,
      lost: possible - score,
      host: target.host,
      cluster: target.cluster || 'default',
      namespace: r.namespace || q.namespace,
      concepts: r.concepts || q.concepts || []
    };
  }).sort((a, b) => Number(a.id) - Number(b.id));

  if (rows.length) {
    const concepts = {};
    for (const row of rows) {
      for (const c of row.concepts) {
        const e = concepts[c] || (concepts[c] = { lost: 0, possible: 0, questions: [] });
        e.lost += row.lost;
        e.possible += row.possible;
        if (row.lost > 0) e.questions.push(`Q${row.id}`);
      }
    }
    const weak = Object.entries(concepts).filter(([, e]) => e.lost > 0).sort((a, b) => b[1].lost - a[1].lost);
    if (weak.length) {
      out.push('## Weak areas', '', 'Points lost per concept (a question counts for each of its concepts):', '');
      out.push('| Concept | Points lost | Questions |', '|---|---|---|');
      weak.forEach(([c, e]) => out.push(`| ${c} | ${e.lost} of ${e.possible} | ${e.questions.join(', ')} |`));
      out.push('');
    }

    out.push('## Questions', '', '| Q | Score | Server | Namespace | Concepts |', '|---|---|---|---|---|');
    rows.forEach((row) => {
      const mark = row.lost === 0 ? '✅' : row.score === 0 ? '❌' : '⚠️';
      out.push(`| Q${row.id} | ${mark} ${row.score}/${row.possible} | ${row.host || ''} | ${row.namespace || ''} | ${row.concepts.join(', ')} |`);
    });
    out.push('');

    const review = rows.filter((row) => row.lost > 0);
    out.push('## Questions to review', '');
    if (!review.length) out.push('Every check passed.', '');
    for (const row of review) {
      out.push(`### Q${row.id}: ${row.score}/${row.possible}${row.host ? ` · ${row.host}` : ''}${row.namespace ? ` · namespace \`${row.namespace}\`` : ''}`, '');
      out.push(quote(row.text), '');
      for (const c of row.checks) {
        out.push(`- ${c.validAnswer ? '✅' : '❌'} ${c.description} (${c.score}/${c.weightage})`);
        if (!c.validAnswer && c.output) {
          out.push('', '  ```text', ...String(c.output).split('\n').map((l) => `  ${l}`), '  ```', '');
        }
      }
      const ns = row.namespace ? `namespaces/${row.namespace}.yaml` : 'cluster-scoped.yaml';
      out.push('', `Your work: \`clusters/${row.cluster}/${ns}\`${row.host ? `, commands and files in \`servers/${row.host}/\`` : ''}.`, '');
      if (answerOf[row.id]) {
        out.push('<details><summary>Reference answer</summary>', '', answerOf[row.id], '', '</details>', '');
      }
    }
  }

  out.push(
    '## What is in this folder', '',
    '| Path | What it holds |',
    '|---|---|',
    '| `result.json` | the grading: every check, its points and what it printed (`output`); `firstGrading` has the same for the first grading, if questions were graded again |',
    '| `questions.json`, `answers.md`, `exam.json` | the questions, the reference answers, the exam settings and times |',
    '| `clusters/<cluster>/namespaces/<ns>.yaml` | every object of that namespace at the end of the exam, in full |',
    '| `clusters/<cluster>/cluster-scoped.yaml` | cluster-wide objects: StorageClasses, PVs, ClusterRoles, ... |',
    '| `clusters/<cluster>/overview.txt`, `events.txt`, `describe-pods.txt`, `logs/` | listing, events, pod details, pod logs |',
    '| `servers/<host>/commands.txt` | every command typed on that server with its time (`bash_history`: the raw file) |',
    '| `servers/<host>/files/`, `files.txt` | the files created or edited there, and when each one last changed |',
    '',
    `To find what to practise, ask Claude Code in this repository, for example: "Analyse exam-reports/${folder}: for every lost point say what I did wrong, the right way to do it and what to practise".`,
    ''
  );
  return out.join('\n');
}

/** REPORT.md of an exam that is still in Redis; null when the exam is unknown */
async function buildReport(examId) {
  const examInfo = await redisClient.getExamInfo(examId);
  if (!examInfo) return null;
  const result = await redisClient.getExamResult(examId);
  const cfg = examInfo.config || {};
  const read = (file) => fs.readFileSync(path.join(process.cwd(), file), 'utf8');
  let questions = [];
  try {
    questions = JSON.parse(read(path.join(examInfo.assetPath || '', cfg.questions || 'assessment.json'))).questions || [];
  } catch (error) {
    logger.warn(`Report of exam ${examId}: could not read the questions`, { error: error.message });
  }
  let answers = '';
  try {
    answers = cfg.answers ? read(cfg.answers) : '';
  } catch (error) {
    logger.warn(`Report of exam ${examId}: could not read the answers`, { error: error.message });
  }
  return renderReport({ examId, examInfo, result, questions, answers });
}

/**
 * The candidate's score at every exam, newest first: the first attempt and its retakes. Only the grading
 * at End Exam counts, never what was graded again after corrections. Sessions nobody started on the exam
 * page (API test runs) are left out.
 * Reads the sessions saved in ./exam-reports and the one that is still open.
 * shortcut: an exam is its lab id + total points, so a lab rewritten with the same total counts as a
 * retake; compare questions.json once that happens
 */
async function examScores(dir = '/exam-reports') {
  const sessions = [];
  const add = (info, result, questions) => {
    const startedAt = info && info.events && info.events.examStartTime;
    if (!startedAt) return;
    const first = result && (result.firstGrading || result);
    const points = first
      ? first.totalPossibleScore
      : sum(questions.flatMap((q) => q.verification.map((v) => v.weightage)));
    sessions.push({ exam: `${info.config.lab}/${points}`, name: info.name, startedAt, first });
  };

  const currentId = await redisClient.getCurrentExamId();
  const current = currentId && await redisClient.getExamResult(currentId);
  if (current) add(await redisClient.getExamInfo(currentId), current);

  for (const folder of fs.existsSync(dir) ? fs.readdirSync(dir) : []) {
    const read = (file) => {
      try {
        const json = JSON.parse(fs.readFileSync(path.join(dir, folder, file), 'utf8'));
        return json.data || json;
      } catch (error) {
        return null; // not every session has every file
      }
    };
    const exam = read('exam.json');
    if (!exam || exam.id === currentId) continue;
    // result-first-grading.json: kept by hand before results carried firstGrading
    add(exam.info, read('result-first-grading.json') || read('result.json'), (read('questions.json') || {}).questions || []);
  }

  const opened = new Set();
  const exams = new Map();
  for (const { exam, name, startedAt, first } of sessions.sort((a, b) => a.startedAt - b.startedAt)) {
    if (!first) {
      opened.add(exam);
      continue;
    }
    const { totalScore, totalPossibleScore, percentageScore } = first;
    const score = { startedAt, totalScore, totalPossibleScore, percentageScore };
    if (exams.has(exam)) exams.get(exam).retakes.push(score);
    else exams.set(exam, { name, ...score, openedBefore: opened.has(exam), retakes: [] });
  }
  return [...exams.values()].reverse();
}

module.exports = {
  reportDirName,
  saveExamReport,
  answerSections,
  renderReport,
  buildReport,
  examScores
};
