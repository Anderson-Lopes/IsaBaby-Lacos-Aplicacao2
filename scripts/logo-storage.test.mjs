import { strict as assert } from 'node:assert';
import { after, before, test } from 'node:test';
import { createServer } from 'vite';

let server;
let logoStorage;
let storage;

before(async () => {
  server = await createServer({
    configFile: false,
    appType: 'custom',
    server: { middlewareMode: true },
    optimizeDeps: { noDiscovery: true, include: [] },
    plugins: [{
      name: 'mock-supabase',
      resolveId(id) {
        if (id === '@/lib/supabase') return '\0mock-supabase';
      },
      load(id) {
        if (id === '\0mock-supabase') return 'export const supabase = globalThis.__logoTestSupabase;';
      },
    }],
  });
  storage = {
    list: async () => ({ data: [], error: null }),
    upload: async () => ({ error: null }),
    getPublicUrl: (name) => ({ data: { publicUrl: `https://example.test/logos/${name}` } }),
  };
  globalThis.__logoTestSupabase = { storage: { from: () => storage } };
  logoStorage = await server.ssrLoadModule('/src/lib/logoStorage.ts');
});

after(async () => {
  delete globalThis.__logoTestSupabase;
  await server?.close();
});

test('loads the most recently updated logo with a cache version', async () => {
  storage.list = async (path, options) => {
    assert.equal(path, '');
    assert.equal(options.search, 'isababy-logo.');
    assert.equal(options.limit, 1);
    assert.deepEqual(options.sortBy, { column: 'updated_at', order: 'desc' });
    return { data: [{ name: 'isababy-logo.png', updated_at: '2026-11-29T22:00:00Z' }], error: null };
  };
  assert.equal(await logoStorage.getLogoUrl(), 'https://example.test/logos/isababy-logo.png?v=2026-11-29T22%3A00%3A00Z');
});

test('reports storage errors rather than treating them as a missing logo', async () => {
  storage.list = async () => ({ data: null, error: { message: 'permission denied' } });
  await assert.rejects(logoStorage.getLogoUrl(), /permission denied/);
});

test('returns a cache-busted URL after uploading a logo', async () => {
  storage.upload = async (name, file, options) => {
    assert.equal(name, 'isababy-logo.jpg');
    assert.equal(file.type, 'image/jpeg');
    assert.equal(options.upsert, true);
    return { error: null };
  };
  const url = await logoStorage.uploadLogo({ type: 'image/jpeg', size: 100 });
  assert.match(url, /^https:\/\/example\.test\/logos\/isababy-logo\.jpg\?v=\d+$/);
});
