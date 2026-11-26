// The release build supplies an integrity hash for each offline asset.
const release = '__RELEASE_ID__';
const assets = '__RESOURCE_MAP__';
const prefix = 'unlock-numbers:' + self.registration.scope + ':';
const cacheName = prefix + release;
const urls = new Map(Object.entries(assets).map(([path, hash]) =>
  [new URL(path, self.registration.scope).href, hash]));

self.addEventListener('install', event => {
  event.waitUntil((async () => {
    const cache = await caches.open(cacheName);
    const requests = [...urls].map(([url, integrity]) =>
      new Request(url, {integrity, cache: 'reload', credentials: 'same-origin'}));
    try {
      await cache.addAll(requests);
    } catch (error) {
      await caches.delete(cacheName);
      throw error;
    }
  })());
});

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.filter(k => k.startsWith(prefix) && k !== cacheName).map(k => caches.delete(k)));
    await self.clients.claim();
  })());
});

async function partialAudio(response, range) {
  const match = /^bytes=(\d*)-(\d*)$/.exec(range);
  if (!match || (!match[1] && !match[2])) return response;
  const blob = await response.blob();
  const start = match[1] ? Number(match[1]) : Math.max(0, blob.size - Number(match[2]));
  const end = match[1] && match[2] ? Math.min(Number(match[2]), blob.size - 1) : blob.size - 1;
  if (start > end || start >= blob.size) {
    return new Response(null, {status: 416, headers: {'Content-Range': 'bytes */' + blob.size}});
  }
  return new Response(blob.slice(start, end + 1), {status: 206, headers: {
    'Content-Type': response.headers.get('Content-Type') || 'audio/wav',
    'Content-Range': 'bytes ' + start + '-' + end + '/' + blob.size,
    'Content-Length': String(end - start + 1),
    'Accept-Ranges': 'bytes',
  }});
}

self.addEventListener('fetch', event => {
  const req = event.request;
  if (req.method !== 'GET' || !req.url.startsWith(self.registration.scope)) return;
  const url = new URL(req.url);
  url.search = '';
  const key = req.mode === 'navigate' ? new URL('index.html', self.registration.scope).href : url.href;
  if (!urls.has(key)) return;
  event.respondWith((async () => {
    const cache = await caches.open(cacheName);
    const cached = await cache.match(key);
    if (!cached) return fetch(req);
    const range = req.headers.get('Range');
    return range && url.pathname.endsWith('.wav') ? partialAudio(cached, range) : cached;
  })());
});
