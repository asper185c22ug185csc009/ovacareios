# OvaCare iOS Appium E2E Suite (400 Test Cases)

Automated **Appium XCUITest** suite for the OvaCare SwiftUI iOS app (`com.saveetha.ovacare`) with a **400-test-case catalog** across 16 modules and formatted **Excel (`.xlsx`)** reporting.

## Generated Excel Report

Output path: `appium-tests/reports/ios-appium-400-test-report.xlsx`

Sheets included:
1. **Executive Summary** — simulator/iOS metadata, counts (Total 400, Live Executed, Passed, Failed, Blocked, Skipped, Not Run), pass rate, overall status
2. **Module Breakdown** — per-module totals and pass rates for all 16 OvaCare modules
3. **400 Test Cases** — `TC-001` to `TC-400` with steps, test data, expected/actual results, status badges, durations, screenshots, and errors
4. **Defect Log** — auto-populated list of any `FAIL` or `BLOCKED` cases

## Run Locally (Booted Simulator)

```bash
# 1. Install Excel reporter dependency (lightweight — uses built-in Node 20 fetch for Appium!)
cd /Users/saill1/Downloads/ovacare/appium-tests
npm install

# 2. Export the 400-case Excel catalog immediately (no Appium needed)
npm run export:catalog

# 3. Start Appium in another terminal (already installed with xcuitest)
appium --address 127.0.0.1 --port 4723

# 4. Run live E2E against your booted iOS Simulator (auto-detected via xcrun simctl!)
npm run test:e2e
```

Optional environment variables:
- `TEST_PATIENT_EMAIL` / `TEST_PATIENT_PASSWORD` — enables live Patient login test
- `TEST_DOCTOR_EMAIL` / `TEST_DOCTOR_PASSWORD` — enables live Doctor login test
- `IOS_DEVICE_NAME`, `IOS_PLATFORM_VERSION`, `IOS_UDID`, `IOS_APP_PATH`, `IOS_BUNDLE_ID`
- `APPIUM_HOST`, `APPIUM_PORT`, `APPIUM_BASE_PATH`

## Download Excel Reports from GitHub Actions

1. Push `.github/` and `appium-tests/` to `main`.
2. Open **Actions → OvaCare iOS Appium E2E & Excel Report** (or click **Run workflow** to pick `e2e` vs `catalog-only` mode).
3. Wait for the `macos-latest` runner to finish, then download **`ovacare-ios-appium-400-report-<run_number>`** under **Artifacts**.
