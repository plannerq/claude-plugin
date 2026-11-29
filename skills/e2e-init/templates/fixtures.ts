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

type Created = { kind: string; id: string; remove: () => Promise<void> }

type Data = {
  /** Creates a <record> for this test; it is removed after the test. Name it after the kind, e.g. createProject. */
  createRecord(fields?: { name?: string }): Promise<{ id: string; name: string }>
}

export const test = base.extend<{ data: Data }>({
  data: async ({ page }, use, testInfo) => {
    // page.request shares the signed-in page's cookies and the project's baseURL. If the app's data API
    // needs something else (a bearer token, a database client), create that here instead.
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
        testInfo.annotations.push({
          type: 'cleanup failed',
          description: `${item.kind} ${item.id}: ${(error as Error).message}`,
        })
      }
    }
  },
})

export { expect }
