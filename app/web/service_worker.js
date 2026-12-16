// Lets the app open offline, once it's been opened online. Flutter no longer
// provides a service worker that does this: the one it generates only removes
// itself.
//
// Everything is fetched from the network when it can be, so that a new
// release is never hidden by the cache, which is only used when the network
// can't be reached.
const cacheName = 'spoilt-supper';

// What the page loads before this service worker can control it, on the first
// visit. Everything else is cached as it's fetched.
const shell = ['./', 'flutter_bootstrap.js', 'icons/Icon-512.png'];

self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil(caches.open(cacheName).then((cache) => cache.addAll(shell)));
});

self.addEventListener('activate', (event) => {
  event.waitUntil(self.clients.claim());
});

self.addEventListener('fetch', (event) => {
  if (event.request.method === 'GET') {
    event.respondWith(respond(event));
  }
});

async function respond(event) {
  const cache = await caches.open(cacheName);
  try {
    const response = await fetch(event.request);
    if (response.status === 200) {
      event.waitUntil(cache.put(event.request, response.clone()));
    }
    return response;
  } catch (error) {
    const cached = await cache.match(event.request);
    if (cached) return cached;
    throw error;
  }
}
