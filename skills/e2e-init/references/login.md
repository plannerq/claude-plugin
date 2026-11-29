# Login recipes

Each recipe fills `e2e/auth.setup.ts`: one `setup(...)` per role, each signing in on a fresh page and saving `playwright/.auth/<role>.json`. Test projects depend on the `setup` project and choose a role with `storageState`.

Common rules:

- Variable names are agreed with the person; the names below are examples. Read them with `requireEnv` (from the templates), which fails with the **names** of the missing variables and never prints a value.
- Use test accounts that exist only in the test environment. They must not have MFA.
- After signing in, wait for something only signed-in users see (by role or label) before saving the state, so a failed login fails here and not in every test.
- **Organisations or workspaces:** if the app has them, select the role's one before saving the state (through the app's switcher, or the provider's API as noted below), so tests start where they expect.

## Clerk

Package: `@clerk/testing` (dev dependency). It bypasses Clerk's bot protection with testing tokens. It needs a **development instance** (keys starting `pk_test_` / `sk_test_`) with the sign-in method you use turned on. Refuse production keys: the gate already rules them out.

Variables in the test run: `CLERK_PUBLISHABLE_KEY` (or the framework's public name, e.g. `NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY`, copied to `CLERK_PUBLISHABLE_KEY` in the config) and `CLERK_SECRET_KEY`, plus each role's email (and password for the password form).

- `clerkSetup()` must run in a **setup project**, not in a function `globalSetup`: it sets `CLERK_FAPI` and `CLERK_TESTING_TOKEN` for the workers, and a function `globalSetup` runs in another process.
- Before `clerk.signIn()`, `page.goto()` a page that loads Clerk and doesn't need a login (e.g. `/` or the sign-in page).
- **Email form (simplest):** `clerk.signIn({ page, emailAddress })` signs in with a sign-in token made with the secret key, so no password is needed.
- **Password form:** `clerk.signIn({ page, signInParams: { strategy: 'password', identifier, password } })`.
- Test emails with `+clerk_test` (e.g. `e2e+clerk_test@example.com`) get no real mail; their verification code is `424242`.
- **Organisations:** after signing in, make the role's organisation active, e.g. `await page.evaluate((id) => window.Clerk.setActive({ organization: id }), orgId)` with the organisation ID from a variable, or through the app's organisation switcher. Then reload and wait for the signed-in page.

```ts
import { clerk, clerkSetup } from '@clerk/testing/playwright'
import { test as setup, expect } from '@playwright/test'
import { requireEnv } from './env'

setup.describe.configure({ mode: 'serial' })

setup('clerk', async () => {
  requireEnv(['CLERK_PUBLISHABLE_KEY', 'CLERK_SECRET_KEY'])
  await clerkSetup()
})

for (const role of ['admin', 'member'] as const) {
  setup(`sign in as ${role}`, async ({ page }) => {
    const [email] = requireEnv([`E2E_${role.toUpperCase()}_EMAIL`])
    await page.goto('/')
    await clerk.signIn({ page, emailAddress: email })
    await page.goto('/dashboard')
    await expect(page.getByRole('navigation')).toBeVisible()
    await page.context().storageState({ path: `playwright/.auth/${role}.json` })
  })
}
```

## Supabase Auth

- **Password accounts: use the plain form recipe** against the app's sign-in page. It is the most faithful and needs no extra keys.
- **Magic link or OAuth only:** make a sign-in link on the server with the **test project's** service role key (`supabase.auth.admin.generateLink({ type: 'magiclink', email })`) and open it in the page.
  - With the implicit flow, `page.goto(data.properties.action_link)` signs the page in.
  - With PKCE (`@supabase/ssr`), open the app's confirm route with the hashed token instead, e.g. `/auth/confirm?token_hash=${data.properties.hashed_token}&type=magiclink`, if the app has such a route; otherwise use a password test account and the form.
  - The service role key variable (e.g. `SUPABASE_SERVICE_ROLE_KEY`) must come from the test env file. The production guard covers `SUPABASE_URL` / `NEXT_PUBLIC_SUPABASE_URL`, so a production key can't be used.

## Auth.js / NextAuth

- **Credentials provider** (email and password): use the plain form recipe.
- **OAuth or email providers only:** there is no password to type. Two options; both need the person's yes:
  - **A test-only credentials provider**, added to the app only when a test variable is set (e.g. `E2E_AUTH=1`) and never in production builds. This changes app code.
  - **Database sessions:** the setup inserts a session row for the test user in the **test** database and sets the session cookie (`authjs.session-token` in v5, `next-auth.session-token` in v4; with the `__Secure-` prefix on https) with `context.addCookies`. JWT sessions can't be made this way without the secret; prefer the first option.

## Plain form

For the app's own sign-in form, or any provider whose page has an email and password form.

```ts
import { test as setup, expect } from '@playwright/test'
import { requireEnv } from './env'

for (const role of ['member'] as const) {
  setup(`sign in as ${role}`, async ({ page }) => {
    const [email, password] = requireEnv([
      `E2E_${role.toUpperCase()}_EMAIL`,
      `E2E_${role.toUpperCase()}_PASSWORD`,
    ])
    await page.goto('/sign-in')
    await page.getByLabel(/email/i).fill(email)
    await page.getByLabel(/password/i).fill(password)
    await page.getByRole('button', { name: /sign in|log in|continue/i }).click()
    await expect(page.getByRole('navigation')).toBeVisible()
    await page.context().storageState({ path: `playwright/.auth/${role}.json` })
  })
}
```

Adapt the labels and the button name to the app's sign-in page (read them from the code or the screen). If the form has two steps (email, then password), fill and continue twice. Never use `page.fill` with CSS selectors; use labels.
