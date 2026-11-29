import { spawnSync } from 'node:child_process';
import { strict as assert } from 'node:assert';
import { test } from 'node:test';

test('bootstrap rejects a different administrative email before contacting Supabase', () => {
  const result = spawnSync(process.execPath, ['scripts/bootstrap-admin.mjs'], {
    encoding: 'utf8',
    env: {
      ...process.env,
      SUPABASE_URL: 'https://example.invalid',
      SUPABASE_SERVICE_ROLE_KEY: 'test-key',
      ADMIN_INITIAL_PASSWORD: 'test-password',
      ADMIN_EMAIL: 'other@example.invalid',
    },
  });

  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /ADMIN_EMAIL must match the authorized administrative email/);
});
