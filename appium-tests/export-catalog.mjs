/**
 * Exports all 400 OvaCare iOS Appium test cases to a styled Excel workbook
 * without requiring a running Appium server or iOS Simulator.
 * Outputs: appium-tests/reports/ios-appium-400-test-report.xlsx
 */
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { generate400TestCases } from './data/test-cases-400.mjs';
import { detectBootedSimulator } from './lib/appium-client.mjs';
import { writeIosExcelReport } from './lib/excel-reporter.mjs';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const REPORT_DIR = path.resolve(process.env.REPORT_DIR || path.join(__dirname, 'reports'));
const REPORT_PATH = path.join(REPORT_DIR, 'ios-appium-400-test-report.xlsx');
const SUMMARY_JSON = path.join(REPORT_DIR, 'ios-appium-summary.json');

async function main() {
  const start = Date.now();
  const cases = generate400TestCases();
  const booted = detectBootedSimulator();

  const summary = await writeIosExcelReport({
    outputPath: REPORT_PATH,
    summaryJsonPath: SUMMARY_JSON,
    title: 'OvaCare iOS — 400 Appium Test Cases Catalog',
    meta: {
      bundleId: process.env.IOS_BUNDLE_ID || 'com.saveetha.ovacare',
      runMode: 'catalog-only',
      deviceName: process.env.IOS_DEVICE_NAME || booted?.name || 'iPhone 16 Pro Max',
      platformVersion: process.env.IOS_PLATFORM_VERSION || booted?.platformVersion || '18.2',
      udid: process.env.IOS_UDID || booted?.udid || 'Auto',
      appiumUrl: 'N/A (Catalog Export)',
      timestamp: new Date().toISOString(),
      durationMs: Date.now() - start,
    },
    cases,
  });

  console.log(`[Catalog Export] Generated ${summary.total} test cases across 16 modules.`);
  console.log(`[Catalog Export] Excel report saved: ${summary.reportPath}`);
}

main().catch((err) => {
  console.error('[Catalog Export] Fatal error:', err);
  process.exit(1);
});
