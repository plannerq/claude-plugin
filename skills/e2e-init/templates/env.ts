// Template for /plannerq:e2e-init: e2e/env.ts, used by the login setup, fixtures and specs.

/** Returns the values of the named variables, or fails naming the missing ones (never values). */
export function requireEnv(names: string[]): string[] {
  const missing = names.filter((name) => !process.env[name])
  if (missing.length) throw new Error(`e2e: set these variables: ${missing.join(', ')}`)
  return names.map((name) => process.env[name] as string)
}
