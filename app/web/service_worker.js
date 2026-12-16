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
  try {
    const response = await fetch(event.request);
    if (response.status === 200) {
      const copy = response.clone();
      event.waitUntil(
        caches.open(cacheName).then((cache) => cache.put(event.request, copy)),
      );
    }
    return response;
  } catch {
    // The page is the same whatever its query string, e.g. from a shared link.
    const ignoreSearch = event.request.mode === 'navigate';
    const cached = await caches.match(event.request, { ignoreSearch });
    return cached ?? Response.error();
  }
}
