/**
 * Styled Excel (.xlsx) report generator for OvaCare iOS Appium 400-test-case suite.
 */
import ExcelJS from 'exceljs';
import fs from 'node:fs';
import path from 'node:path';

const THEME = {
  primaryDark: 'FF4D2680',
  primary: 'FF7D52D9',
  primarySoft: 'FFF3ECFF',
  border: 'FFD9CCF2',
  textDark: 'FF2E1959',
  white: 'FFFFFFFF',
  zebra: 'FFFAF7FF',
  passBg: 'FFDCFCE7',
  passText: 'FF166534',
  failBg: 'FFFEE2E2',
  failText: 'FF991B1B',
  blockedBg: 'FFFFEDD5',
  blockedText: 'FF9A3412',
  skipBg: 'FFF1F5F9',
  skipText: 'FF475569',
  notRunBg: 'FFE0F2FE',
  notRunText: 'FF075985',
  criticalBg: 'FFFECACA',
  criticalText: 'FF7F1D1D',
  highBg: 'FFFFEDD5',
  highText: 'FF9A3412',
  mediumBg: 'FFFEF9C3',
  mediumText: 'FF854D0E',
  lowBg: 'FFE0F2FE',
  lowText: 'FF075985',
};

const THIN_BORDER = {
  top: { style: 'thin', color: { argb: THEME.border } },
  left: { style: 'thin', color: { argb: THEME.border } },
  bottom: { style: 'thin', color: { argb: THEME.border } },
  right: { style: 'thin', color: { argb: THEME.border } },
};

function applyBadge(cell, value) {
  const key = String(value || '').toUpperCase();
  const map = {
    PASS: [THEME.passBg, THEME.passText],
    FAIL: [THEME.failBg, THEME.failText],
    BLOCKED: [THEME.blockedBg, THEME.blockedText],
    SKIPPED: [THEME.skipBg, THEME.skipText],
    'NOT RUN': [THEME.notRunBg, THEME.notRunText],
    CRITICAL: [THEME.criticalBg, THEME.criticalText],
    HIGH: [THEME.highBg, THEME.highText],
    MEDIUM: [THEME.mediumBg, THEME.mediumText],
    LOW: [THEME.lowBg, THEME.lowText],
  };
  const style = map[key];
  if (!style) return;
  cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: style[0] } };
  cell.font = { name: 'Calibri', size: 10, bold: true, color: { argb: style[1] } };
  cell.alignment = { vertical: 'middle', horizontal: 'center' };
}

function addBanner(sheet, title, subtitle, colSpan) {
  sheet.mergeCells(1, 1, 1, colSpan);
  const t = sheet.getCell(1, 1);
  t.value = title;
  t.font = { name: 'Calibri', size: 16, bold: true, color: { argb: THEME.white } };
  t.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: THEME.primaryDark } };
  t.alignment = { vertical: 'middle', horizontal: 'left', indent: 1 };
  sheet.getRow(1).height = 34;

  sheet.mergeCells(2, 1, 2, colSpan);
  const s = sheet.getCell(2, 1);
  s.value = subtitle;
  s.font = { name: 'Calibri', size: 10, italic: true, color: { argb: THEME.textDark } };
  s.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: THEME.primarySoft } };
  s.alignment = { vertical: 'middle', horizontal: 'left', indent: 1 };
  sheet.getRow(2).height = 20;
}

function addTable(sheet, columns, rows, headerRowIndex = 1, autoFilter = true) {
  const header = sheet.getRow(headerRowIndex);
  columns.forEach((col, i) => {
    const c = header.getCell(i + 1);
    c.value = col.header;
    c.font = { name: 'Calibri', size: 11, bold: true, color: { argb: THEME.white } };
    c.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: THEME.primary } };
    c.alignment = { vertical: 'middle', horizontal: col.align || 'left', wrapText: true };
    c.border = THIN_BORDER;
    sheet.getColumn(i + 1).width = col.width || 16;
  });
  header.height = 26;

  rows.forEach((rowObj, idx) => {
    const row = sheet.getRow(headerRowIndex + 1 + idx);
    const bg = idx % 2 === 1 ? THEME.zebra : THEME.white;
    let maxLines = 1;

    columns.forEach((col, ci) => {
      const c = row.getCell(ci + 1);
      const val = rowObj[col.key] ?? '';
      c.value = val;
      c.font = { name: 'Calibri', size: 10, color: { argb: THEME.textDark } };
      c.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: bg } };
      c.border = THIN_BORDER;
      c.alignment = {
        vertical: 'top',
        horizontal: col.align || 'left',
        wrapText: true,
      };
      if (col.numFmt) c.numFmt = col.numFmt;
      if (col.badge) applyBadge(c, val);
      if (typeof val === 'string' && col.width) {
        const lines = val
          .split('\n')
          .reduce((acc, l) => acc + Math.max(1, Math.ceil(l.length / Math.max(col.width - 2, 10))), 0);
        if (lines > maxLines) maxLines = lines;
      }
    });
    row.height = Math.min(Math.max(20, maxLines * 14 + 4), 110);
  });

  if (autoFilter && rows.length > 0) {
    sheet.autoFilter = {
      from: { row: headerRowIndex, column: 1 },
      to: { row: headerRowIndex + rows.length, column: columns.length },
    };
  }
  sheet.views = [{ state: 'frozen', ySplit: headerRowIndex }];
}

export async function writeIosExcelReport({ outputPath, summaryJsonPath, title, meta, cases }) {
  fs.mkdirSync(path.dirname(outputPath), { recursive: true });

  const total = cases.length;
  const passed = cases.filter((c) => c.status === 'PASS').length;
  const failed = cases.filter((c) => c.status === 'FAIL').length;
  const blocked = cases.filter((c) => c.status === 'BLOCKED').length;
  const skipped = cases.filter((c) => c.status === 'SKIPPED').length;
  const notRun = cases.filter((c) => c.status === 'NOT RUN').length;
  const executed = passed + failed;
  const passRatePct = executed > 0 ? Number(((passed / executed) * 100).toFixed(2)) : 0;
  const overallStatus = failed > 0 ? 'FAIL' : passed > 0 ? 'PASS' : 'NOT RUN';

  // Build module breakdown
  const modMap = new Map();
  for (const tc of cases) {
    if (!modMap.has(tc.module)) {
      modMap.set(tc.module, { module: tc.module, total: 0, passed: 0, failed: 0, blocked: 0, skipped: 0, notRun: 0 });
    }
    const m = modMap.get(tc.module);
    m.total += 1;
    if (tc.status === 'PASS') m.passed += 1;
    else if (tc.status === 'FAIL') m.failed += 1;
    else if (tc.status === 'BLOCKED') m.blocked += 1;
    else if (tc.status === 'SKIPPED') m.skipped += 1;
    else m.notRun += 1;
  }
  const moduleRows = [...modMap.values()].map((m) => {
    const ex = m.passed + m.failed;
    return {
      ...m,
      executed: ex,
      passRatePct: ex > 0 ? `${((m.passed / ex) * 100).toFixed(1)}%` : 'N/A',
    };
  });

  const defects = cases
    .filter((c) => c.status === 'FAIL' || c.status === 'BLOCKED')
    .map((c, idx) => ({
      defectId: `DEF-${String(idx + 1).padStart(3, '0')}`,
      tcId: c.id,
      module: c.module,
      priority: c.priority,
      status: c.status,
      summary: c.actualResult || c.expectedResult,
      error: c.errorDetails || '',
      screenshot: c.screenshot || '',
    }));

  const wb = new ExcelJS.Workbook();
  wb.creator = 'OvaCare iOS Appium QA';
  wb.created = new Date();
  wb.title = title;

  // Sheet 1: Executive Summary
  const summarySheet = wb.addWorksheet('Executive Summary');
  addBanner(
    summarySheet,
    title,
    `Bundle: ${meta.bundleId} • Device: ${meta.deviceName} (iOS ${meta.platformVersion}) • Generated ${meta.timestamp}`,
    4
  );

  const summaryRows = [
    ['Application Bundle ID', meta.bundleId],
    ['Run Mode', meta.runMode],
    ['Simulator / Device', `${meta.deviceName} (iOS ${meta.platformVersion})`],
    ['Simulator UDID', meta.udid || 'Auto / CI'],
    ['Appium Endpoint', meta.appiumUrl || 'N/A (Catalog Export)'],
    ['Total Test Cases', total],
    ['Executed Live via Appium', executed],
    ['Passed', passed],
    ['Failed', failed],
    ['Blocked', blocked],
    ['Skipped (Creds / Manual / API)', skipped],
    ['Not Run (Catalog Mode)', notRun],
    ['Live Execution Pass Rate (%)', `${passRatePct}%`],
    ['Duration (ms)', meta.durationMs],
    ['Overall Status', overallStatus],
  ];

  const sumHeader = summarySheet.getRow(4);
  ['Metric', 'Value'].forEach((h, i) => {
    const c = sumHeader.getCell(i + 1);
    c.value = h;
    c.font = { name: 'Calibri', size: 11, bold: true, color: { argb: THEME.white } };
    c.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: THEME.primary } };
    c.border = THIN_BORDER;
    c.alignment = { vertical: 'middle', horizontal: i === 0 ? 'left' : 'right', indent: 1 };
  });
  sumHeader.height = 24;

  summaryRows.forEach(([k, v], idx) => {
    const r = summarySheet.getRow(5 + idx);
    const bg = idx % 2 === 1 ? THEME.zebra : THEME.white;
    const ck = r.getCell(1);
    const cv = r.getCell(2);
    ck.value = k;
    cv.value = v;
    ck.font = { name: 'Calibri', size: 11, bold: true, color: { argb: THEME.textDark } };
    ck.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: bg } };
    ck.border = THIN_BORDER;
    ck.alignment = { vertical: 'middle', horizontal: 'left', indent: 1 };
    cv.font = { name: 'Calibri', size: 11, color: { argb: THEME.textDark } };
    cv.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: bg } };
    cv.border = THIN_BORDER;
    cv.alignment = { vertical: 'middle', horizontal: 'right', indent: 1 };
    if (k === 'Overall Status') applyBadge(cv, v);
    r.height = 22;
  });
  summarySheet.getColumn(1).width = 36;
  summarySheet.getColumn(2).width = 48;

  // Sheet 2: Module Breakdown
  const modSheet = wb.addWorksheet('Module Breakdown');
  addTable(
    modSheet,
    [
      { header: 'Module', key: 'module', width: 34 },
      { header: 'Total Cases', key: 'total', width: 13, align: 'center' },
      { header: 'Live Executed', key: 'executed', width: 14, align: 'center' },
      { header: 'Passed', key: 'passed', width: 10, align: 'center' },
      { header: 'Failed', key: 'failed', width: 10, align: 'center' },
      { header: 'Blocked', key: 'blocked', width: 10, align: 'center' },
      { header: 'Skipped', key: 'skipped', width: 10, align: 'center' },
      { header: 'Not Run', key: 'notRun', width: 10, align: 'center' },
      { header: 'Pass Rate', key: 'passRatePct', width: 12, align: 'center' },
    ],
    moduleRows
  );

  // Sheet 3: 400 Test Cases
  const casesSheet = wb.addWorksheet('400 Test Cases');
  addTable(
    casesSheet,
    [
      { header: 'TC ID', key: 'id', width: 10, align: 'center' },
      { header: 'Module', key: 'module', width: 26 },
      { header: 'Sub-Module', key: 'subModule', width: 22 },
      { header: 'Priority', key: 'priority', width: 11, align: 'center', badge: true },
      { header: 'Type', key: 'type', width: 14, align: 'center' },
      { header: 'Mode', key: 'automation', width: 16, align: 'center' },
      { header: 'Test Case Title', key: 'title', width: 36 },
      { header: 'Preconditions', key: 'preconditions', width: 28 },
      { header: 'Test Steps', key: 'steps', width: 44 },
      { header: 'Test Data', key: 'testData', width: 26 },
      { header: 'Expected Result', key: 'expectedResult', width: 38 },
      { header: 'Actual Result', key: 'actualResult', width: 36 },
      { header: 'Status', key: 'status', width: 12, align: 'center', badge: true },
      { header: 'Duration (ms)', key: 'durationMs', width: 14, align: 'right' },
      { header: 'Screenshot', key: 'screenshot', width: 26 },
      { header: 'Error Details', key: 'errorDetails', width: 36 },
    ],
    cases
  );

  // Sheet 4: Defect Log
  const defSheet = wb.addWorksheet('Defect Log');
  addTable(
    defSheet,
    [
      { header: 'Defect ID', key: 'defectId', width: 12, align: 'center' },
      { header: 'TC ID', key: 'tcId', width: 10, align: 'center' },
      { header: 'Module', key: 'module', width: 26 },
      { header: 'Priority', key: 'priority', width: 11, align: 'center', badge: true },
      { header: 'Status', key: 'status', width: 12, align: 'center', badge: true },
      { header: 'Summary', key: 'summary', width: 42 },
      { header: 'Error Details', key: 'error', width: 42 },
      { header: 'Screenshot', key: 'screenshot', width: 28 },
    ],
    defects
  );

  await wb.xlsx.writeFile(outputPath);

  const summary = {
    title,
    ...meta,
    total,
    executed,
    passed,
    failed,
    blocked,
    skipped,
    notRun,
    passRatePct,
    overallStatus,
    reportPath: outputPath,
  };

  if (summaryJsonPath) {
    fs.writeFileSync(summaryJsonPath, JSON.stringify(summary, null, 2), 'utf8');
  }

  if (process.env.GITHUB_STEP_SUMMARY) {
    const md = [
      '## OvaCare iOS Appium E2E Report (400 Test Cases)',
      '',
      `**Status:** \`${overallStatus}\` • **Device:** ${meta.deviceName} (iOS ${meta.platformVersion}) • **Mode:** \`${meta.runMode}\``,
      '',
      '| Metric | Value |',
      '| --- | --- |',
      `| Total Test Cases | ${total} |`,
      `| Live Executed | ${executed} |`,
      `| Passed | ${passed} |`,
      `| Failed | ${failed} |`,
      `| Blocked | ${blocked} |`,
      `| Skipped | ${skipped} |`,
      `| Not Run | ${notRun} |`,
      `| Live Pass Rate | ${passRatePct}% |`,
      '',
      '> Download **`ios-appium-400-test-report.xlsx`** (and any failure screenshots) from **Artifacts** below.',
      '',
    ].join('\n');
    fs.appendFileSync(process.env.GITHUB_STEP_SUMMARY, md, 'utf8');
  }

  return summary;
}
