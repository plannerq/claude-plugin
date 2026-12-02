// Loads e2e-init's Playwright config template with stand-ins for @playwright/test and dotenv, and checks
// what the config does for a few base URLs. Usage: node scripts/check-config-template.mjs
// Prints one line per failure and exits 1 if any.
import { cpSync, mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join, resolve } from 'node:path'
import { pathToFileURL } from 'node:url'

const template = resolve(import.meta.dirname, '../skills/e2e-init/templates/playwright.config.ts')
const dir = mkdtempSync(join(tmpdir(), 'e2e-init-config-'))
const failures = []

function stub(name, source) {
  const pkg = join(dir, 'node_modules', name)
  mkdirSync(pkg, { recursive: true })
  writeFileSync(join(pkg, 'package.json'), JSON.stringify({ name, type: 'module', main: 'index.js' }))
  writeFileSync(join(pkg, 'index.js'), source)
}

try {
  stub('@playwright/test', 'export const defineConfig = (c) => c\nexport const devices = { "Desktop Chrome": {} }\n')
  stub('dotenv', 'export default { config() {} }\n')
  writeFileSync(join(dir, 'package.json'), JSON.stringify({ type: 'module' }))

  // The template's placeholders for required variables become real names here.
  const required = ['<DATABASE_OR_AUTH_URL_VARIABLE>', '<AUTH_KEY_VARIABLE>']
  const cases = [
    { baseURL: undefined, port: 3100, local: true },
    { baseURL: 'http://localhost:3000', port: 3000, local: true },
    { baseURL: 'http://127.0.0.1:4321/', port: 4321, local: true },
    { baseURL: 'http://localhost', port: 80, local: true },
    { baseURL: 'https://preview-123.example.dev', local: false },
  ]

  let n = 0
  for (const c of cases) {
    const file = join(dir, `config-${n++}.mjs`)
    cpSync(template, file)
    for (const name of required) process.env[name] = 'value'
    delete process.env.E2E_PORT
    if (c.baseURL) process.env.E2E_BASE_URL = c.baseURL
    else delete process.env.E2E_BASE_URL
    process.chdir(dir)
    const config = (await import(pathToFileURL(file).href)).default
    const label = `E2E_BASE_URL=${c.baseURL ?? '(unset)'}`

    // PQ-200: a local base URL's port is the port the dev server starts on and is waited for.
    if (c.local) {
      const ws = config.webServer
      if (!ws) {
        failures.push(`${label}: no webServer for a local base URL`)
      } else {
        const started = /--port[ =]?\$?\{?(\d+)/.exec(ws.command)?.[1]
        const waited = new URL(ws.url.replace(/<[^>]*>/g, '')).port || '80'
        if (started !== String(c.port)) failures.push(`${label}: server starts on port ${started}, expected ${c.port}`)
        if (waited !== String(c.port)) failures.push(`${label}: webServer waits on port ${waited}, expected ${c.port}`)
        if (config.use.baseURL.replace(/\/$/, '') !== new URL(ws.url.replace(/<[^>]*>/g, '')).origin)
          failures.push(`${label}: tests use ${config.use.baseURL}, the server is waited for at ${ws.url}`)
      }
      // PQ-203: a dev server compiles routes on first visit; the defaults (30 s, 5 s, several workers) fail.
      if (!(config.timeout >= 60_000)) failures.push(`${label}: test timeout ${config.timeout ?? 'default 30 s'}, expected at least 60 s with a dev server`)
      if (!(config.expect?.timeout >= 10_000)) failures.push(`${label}: assertion timeout ${config.expect?.timeout ?? 'default 5 s'}, expected at least 10 s with a dev server`)
      if (config.workers !== 1) failures.push(`${label}: workers ${config.workers ?? 'default (half the CPUs)'}, expected 1 with a dev server`)
      const setup = config.projects.find((p) => p.name === 'setup')
      if (!(setup?.timeout >= 120_000)) failures.push(`${label}: login setup timeout ${setup?.timeout ?? 'the test timeout'}, expected at least 120 s with a dev server`)
    } else if (config.webServer) {
      failures.push(`${label}: starts a dev server for a non-local base URL`)
    }
  }
} finally {
  rmSync(dir, { recursive: true, force: true })
}

for (const f of failures) console.log(f)
process.exit(failures.length ? 1 : 0)
