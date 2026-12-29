const CACHE_NAME = 'lobera-offline-v10';
const ASSETS = [
  './',
  './index.html',
  './estilos.css',
  './app.js',
  './pdf.js',
  './interactivo.js',
  './manifest.json',
  './icon.svg',
  'https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js'
];

self.addEventListener('install', event => {
  event.waitUntil(caches.open(CACHE_NAME).then(cache => Promise.all(ASSETS.map(u => cache.add(u).catch(() => null)))));
  self.skipWaiting();
});

self.addEventListener('activate', event => {
  event.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(k => k !== CACHE_NAME).map(k => caches.delete(k)))));
  self.clients.claim();
});

self.addEventListener('fetch', event => {
  if (event.request.method !== 'GET') return;
  event.respondWith((async () => {
    const ctrl = new AbortController();
    const timer = setTimeout(() => ctrl.abort(), 2500);
    try {
      const netRes = await fetch(event.request, { signal: ctrl.signal });
      clearTimeout(timer);
      if (netRes && netRes.status === 200) {
        const copy = netRes.clone();
        caches.open(CACHE_NAME).then(c => c.put(event.request, copy));
      }
      return netRes;
    } catch (_) {
      clearTimeout(timer);
      return caches.match(event.request);
    }
  })());
});
