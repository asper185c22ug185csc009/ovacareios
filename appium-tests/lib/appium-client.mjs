/**
 * Lightweight W3C WebDriver client for Appium 2/3 + XCUITest.
 * Uses Node 20 built-in fetch so no heavy webdriverio dependency tree is required.
 */
import { execSync } from 'node:child_process';

export function detectBootedSimulator() {
  try {
    const raw = execSync('xcrun simctl list devices booted -j', { encoding: 'utf8' });
    const parsed = JSON.parse(raw);
    for (const [runtime, devices] of Object.entries(parsed.devices || {})) {
      const booted = devices.find((d) => d.state === 'Booted');
      if (booted) {
        const match = runtime.match(/iOS[-.](\d+)[-.](\d+)/i);
        const version = match ? `${match[1]}.${match[2]}` : '';
        return { name: booted.name, udid: booted.udid, platformVersion: version };
      }
    }
  } catch {
    // Non-macOS or simctl unavailable
  }
  return null;
}

export class AppiumClient {
  constructor({ host = '127.0.0.1', port = 4723, path = '', requestTimeoutMs = Number(process.env.APPIUM_REQUEST_TIMEOUT_MS || 60000) } = {}) {
    const cleanPath = path ? `/${path.replace(/^\/+|\/+$/g, '')}` : '';
    this.baseUrl = `http://${host}:${port}${cleanPath}`;
    this.requestTimeoutMs = requestTimeoutMs;
    this.sessionId = null;
  }

  async request(method, endpoint, body = undefined, timeoutMs = this.requestTimeoutMs) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), timeoutMs);
    try {
      const res = await fetch(`${this.baseUrl}${endpoint}`, {
        method,
        headers: { 'Content-Type': 'application/json' },
        body: body !== undefined ? JSON.stringify(body) : undefined,
        signal: controller.signal,
      });
      const text = await res.text();
      let json = {};
      try {
        json = text ? JSON.parse(text) : {};
      } catch {
        throw new Error(`Non-JSON response from Appium (${res.status}): ${text.slice(0, 200)}`);
      }
      if (!res.ok || (json.value && json.value.error)) {
        const err = json.value?.error || `HTTP ${res.status}`;
        const msg = json.value?.message || text.slice(0, 200);
        throw new Error(`Appium error [${err}]: ${msg}`);
      }
      return json.value;
    } finally {
      clearTimeout(timer);
    }
  }

  async isServerReady() {
    try {
      const status = await this.request('GET', '/status', undefined, 5000);
      return Boolean(status?.ready ?? true);
    } catch {
      return false;
    }
  }

  async createSession(capabilities, timeoutMs = Number(process.env.SESSION_TIMEOUT_MS || 420000)) {
    const res = await this.request(
      'POST',
      '/session',
      { capabilities: { alwaysMatch: capabilities, firstMatch: [{}] } },
      timeoutMs
    );
    this.sessionId = res.sessionId || res.capabilities?.sessionId;
    if (!this.sessionId) {
      throw new Error('Appium did not return a sessionId');
    }
    return res;
  }

  async deleteSession() {
    if (!this.sessionId) return;
    const id = this.sessionId;
    this.sessionId = null;
    try {
      await this.request('DELETE', `/session/${id}`, undefined, 15000);
    } catch {
      // Ignore cleanup errors
    }
  }

  async findElement(using, value) {
    const el = await this.request('POST', `/session/${this.sessionId}/element`, { using, value });
    return el['element-6066-11e4-a52e-4f735466cecf'] || el.ELEMENT;
  }

  async findElements(using, value) {
    const list = await this.request('POST', `/session/${this.sessionId}/elements`, { using, value });
    return (list || []).map((el) => el['element-6066-11e4-a52e-4f735466cecf'] || el.ELEMENT);
  }

  async waitForElement(using, value, timeoutMs = 15000, pollMs = 500) {
    const deadline = Date.now() + timeoutMs;
    let lastErr;
    while (Date.now() < deadline) {
      try {
        const id = await this.findElement(using, value);
        if (id) return id;
      } catch (err) {
        lastErr = err;
      }
      await new Promise((r) => setTimeout(r, pollMs));
    }
    throw new Error(`Timed out waiting for element (${using}=${value}): ${lastErr?.message || 'not found'}`);
  }

  async exists(using, value, timeoutMs = 4000) {
    try {
      await this.waitForElement(using, value, timeoutMs);
      return true;
    } catch {
      return false;
    }
  }

  async click(elementId) {
    return this.request('POST', `/session/${this.sessionId}/element/${elementId}/click`, {});
  }

  async sendKeys(elementId, text) {
    return this.request('POST', `/session/${this.sessionId}/element/${elementId}/value`, {
      text: String(text),
      value: String(text).split(''),
    });
  }

  async clear(elementId) {
    return this.request('POST', `/session/${this.sessionId}/element/${elementId}/clear`, {});
  }

  async getText(elementId) {
    return this.request('GET', `/session/${this.sessionId}/element/${elementId}/text`);
  }

  async getAttribute(elementId, name) {
    return this.request('GET', `/session/${this.sessionId}/element/${elementId}/attribute/${name}`);
  }

  async getPageSource() {
    return this.request('GET', `/session/${this.sessionId}/source`);
  }

  async getScreenshotBase64() {
    return this.request('GET', `/session/${this.sessionId}/screenshot`);
  }

  async getWindowRect() {
    return this.request('GET', `/session/${this.sessionId}/window/rect`);
  }

  async getOrientation() {
    return this.request('GET', `/session/${this.sessionId}/orientation`);
  }

  async back() {
    return this.request('POST', `/session/${this.sessionId}/back`, {});
  }

  async executeScript(script, args = [], timeoutMs = this.requestTimeoutMs) {
    return this.request('POST', `/session/${this.sessionId}/execute/sync`, { script, args }, timeoutMs);
  }

  async terminateApp(bundleId) {
    return this.executeScript('mobile: terminateApp', [{ bundleId }], 90000);
  }

  async activateApp(bundleId) {
    return this.executeScript('mobile: activateApp', [{ bundleId }], 90000);
  }

  async hideKeyboard() {
    try {
      await this.executeScript('mobile: hideKeyboard', [{ keys: ['Done', 'Return', 'return'] }]);
    } catch {
      // Keyboard might already be dismissed
    }
  }
}
