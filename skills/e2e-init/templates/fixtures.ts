// Template for /plannerq:e2e-init: e2e/fixtures.ts. Test data that each test creates and removes itself.
// Adapt the helpers to how the project creates records (the app's API with the role's session, or the
// database client with the test environment's keys). Specs import { test, expect } from './fixtures'.
import { test as base, expect } from '@playwright/test'

// Set once per run in playwright.config.ts (CI sets it from its run number), shared by every worker.
const RUN_ID = process.env.E2E_RUN_ID ?? 'local'
let counter = 0

/** A name no person types and no other run uses: e2e-<run id>-<label>-<worker>-<n>. */
export function uniqueName(label: string): string {
  counter += 1
  return `e2e-${RUN_ID}-${label}-${process.env.TEST_WORKER_INDEX ?? 0}-${counter}`
}

// A key that bypasses access rules (a service role or secret key) is used in Node only: send it with
// Node's fetch, never with `page.request` or the `request` fixture. Those send the browser's user
// agent (e.g. under the Desktop Chrome project), and services can refuse a secret key from what looks
// like a browser: Supabase answers 401 "Forbidden use of secret API key in browser".
// Supabase: the new sb_secret_… keys go in `apikey` only (they aren't JWTs, so never in an
// Authorization header); a legacy service_role key goes in `apikey` and `Authorization: Bearer`.
// Delete this helper when the app's own API (with the role's session) can remove the records.
async function secretFetch(path: string, init: { method?: string; body?: unknown } = {}) {
  const url = process.env['<DATA_URL_VARIABLE>']
  const key = process.env['<SECRET_KEY_VARIABLE>']
  if (!url || !key) throw new Error('e2e data: set <DATA_URL_VARIABLE> and <SECRET_KEY_VARIABLE>')
  const res = await fetch(`${url}${path}`, {
    method: init.method ?? 'GET',
    headers: { apikey: key, 'Content-Type': 'application/json' },
    body: init.body === undefined ? undefined : JSON.stringify(init.body),
  })
  // The status and the service's message; never the key.
  if (!res.ok) {
    const what = `${init.method ?? 'GET'} ${path.split('?')[0]}`
    throw new Error(`${what}: HTTP ${res.status} ${await res.text()}`)
  }
  return res
}

type Created = { kind: string; id: string; remove: () => Promise<void> }

type Data = {
  /** Creates a <record> for this test; it is removed after the test. Name it after the kind, e.g. createProject. */
  createRecord(fields?: { name?: string }): Promise<{ id: string; name: string }>
}

export const test = base.extend<{ data: Data }>({
  data: async ({ page }, use, testInfo) => {
    // page.request shares the signed-in page's cookies and the project's baseURL. If the app's data API
    // needs something else (a bearer token, a database client), create that here instead. Calls with a
    // secret key go through secretFetch (above), not through page.request.
    const request = page.request
    const created: Created[] = []

    await use({
      async createRecord(fields = {}) {
        const name = fields.name ?? uniqueName('<record>')
        const res = await request.post('<api path>', { data: { name } })
        expect(res.ok(), `create <record>: HTTP ${res.status()}`).toBeTruthy()
        const { id } = await res.json()
        created.push({
          kind: '<record>',
          id,
          remove: async () => {
            const del = await request.delete(`<api path>/${id}`)
            // Already gone is fine.
            if (!del.ok() && del.status() !== 404) throw new Error(`HTTP ${del.status()}`)
            // Or, where only a secret key may delete it (e.g. Supabase's REST API):
            // await secretFetch(`/rest/v1/<table>?id=eq.${id}`, { method: 'DELETE' })
          },
        })
        return { id, name }
      },
    })

    // Remove only what this test created, newest first (children before parents).
    // Never delete by searching for a name, a prefix or all records of a kind.
    for (const item of created.reverse()) {
      try {
        await item.remove()
      } catch (error) {
        // It doesn't fail the test. Annotations show only in the HTML report, so print it too: the
        // list and line reporters show it in the run's output.
        const description = `${item.kind} ${item.id}: ${(error as Error).message}`
        testInfo.annotations.push({ type: 'cleanup failed', description })
        console.error(`cleanup failed in "${testInfo.title}": ${description}`)
      }
    }
  },
})

export { expect }
