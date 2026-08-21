// Service Worker for MessMate PWA
// ================================
//
// Handles:
// - Caching assets for offline use
// - Background sync for meal bookings
// - Push notifications
// - Request handling (network-first for API, cache-first for assets)

const CACHE_NAME = 'messmate-v1';
const OFFLINE_URL = '/';

// Assets to cache immediately
const PRECACHE_ASSETS = [
  '/',
  '/index.html',
  '/manifest.json',
  '/flutter.js',
  '/main.dart.js',
  '/styles.css',
  'icons/Icon-192.png',
  'icons/Icon-512.png',
];

// ============================================================
// INSTALL EVENT - Cache static assets
// ============================================================

self.addEventListener('install', (event) => {
  console.log('[ServiceWorker] Installing...');

  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => {
      console.log('[ServiceWorker] Caching app shell');
      return cache.addAll(PRECACHE_ASSETS);
    })
      .then(() => {
        console.log('[ServiceWorker] Install complete');
        self.skipWaiting(); // Force activate immediately
      })
      .catch((error) => {
        console.error('[ServiceWorker] Install failed:', error);
      })
  );
});

// ============================================================
// ACTIVATE EVENT - Clean up old caches
// ============================================================

self.addEventListener('activate', (event) => {
  console.log('[ServiceWorker] Activating...');

  event.waitUntil(
    caches.keys().then((cacheNames) => {
      return Promise.all(
        cacheNames
          .filter((cacheName) => cacheName !== CACHE_NAME)
          .map((cacheName) => {
            console.log('[ServiceWorker] Deleting old cache:', cacheName);
            return caches.delete(cacheName);
          })
      );
    })
      .then(() => {
        console.log('[ServiceWorker] Activated');
        self.clients.matchAll().then((clients) => {
          clients.forEach((client) => {
            client.postMessage({
              type: 'CACHE_UPDATED',
              message: 'App has been updated. Refresh to see changes.',
            });
          });
        });
      })
  );
});

// ============================================================
// FETCH EVENT - Handle requests with caching strategy
// ============================================================

self.addEventListener('fetch', (event) => {
  const { request } = event;
  const url = new URL(request.url);

  // Skip cross-origin requests
  if (url.origin !== location.origin) {
    return;
  }

  // Skip certain requests
  if (request.method !== 'GET') {
    return; // Only cache GET requests
  }

  // STRATEGY 1: Network-first for API calls
  // Try network, fall back to cache, fall back to offline page
  if (url.pathname.startsWith('/api/')) {
    event.respondWith(networkFirst(request));
    return;
  }

  // STRATEGY 2: Cache-first for assets (images, CSS, JS)
  if (
    request.destination === 'image' ||
    request.destination === 'style' ||
    request.destination === 'script' ||
    url.pathname.endsWith('.wasm')
  ) {
    event.respondWith(cacheFirst(request));
    return;
  }

  // DEFAULT: Stale-while-revalidate for HTML and other content
  event.respondWith(staleWhileRevalidate(request));
});

// ============================================================
// CACHING STRATEGIES
// ============================================================

/**
 * Network First Strategy
 * Try network, fall back to cache
 * Good for: API calls, frequently updated content
 */
async function networkFirst(request) {
  const cacheName = 'messmate-api-cache';

  try {
    // Try network
    const response = await fetch(request);

    // Cache successful responses
    if (response.ok) {
      const cache = await caches.open(cacheName);
      cache.put(request, response.clone());
    }

    return response;
  } catch (error) {
    console.warn('[ServiceWorker] Network failed, using cache:', request.url);

    // Fall back to cache
    const cachedResponse = await caches.match(request);
    if (cachedResponse) {
      return cachedResponse;
    }

    // If not in cache, return offline page
    return caches.match(OFFLINE_URL);
  }
}

/**
 * Cache First Strategy
 * Use cache, update in background
 * Good for: Assets (images, CSS, JS), rarely changed content
 */
async function cacheFirst(request) {
  const cache = await caches.open(CACHE_NAME);
  const cachedResponse = await cache.match(request);

  if (cachedResponse) {
    return cachedResponse;
  }

  try {
    const response = await fetch(request);
    if (response.ok) {
      cache.put(request, response.clone());
    }
    return response;
  } catch (error) {
    console.warn('[ServiceWorker] Failed to fetch:', request.url);
    // Return a placeholder or offline response
    if (request.destination === 'image') {
      return new Response(
        '<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100"><rect fill="#e0e0e0" width="100" height="100"/></svg>',
        { headers: { 'Content-Type': 'image/svg+xml' } }
      );
    }
    return new Response('Offline', { status: 503 });
  }
}

/**
 * Stale While Revalidate Strategy
 * Return cache immediately, update in background
 * Good for: Pages, frequently accessed content
 */
async function staleWhileRevalidate(request) {
  const cache = await caches.open(CACHE_NAME);
  const cachedResponse = await cache.match(request);

  // Return cache immediately
  if (cachedResponse) {
    // Update cache in background
    fetch(request).then((response) => {
      if (response.ok) {
        cache.put(request, response.clone());
      }
    }).catch(() => {
      // Network failed, that's OK - we already returned cached version
    });

    return cachedResponse;
  }

  // No cache, must use network
  try {
    const response = await fetch(request);
    if (response.ok) {
      cache.put(request, response.clone());
    }
    return response;
  } catch (error) {
    console.warn('[ServiceWorker] Failed:', request.url);
    return caches.match(OFFLINE_URL);
  }
}

// ============================================================
// PUSH NOTIFICATIONS
// ============================================================

self.addEventListener('push', (event) => {
  if (!event.data) {
    console.log('[ServiceWorker] Push received but no data');
    return;
  }

  const data = event.data.json();

  const options = {
    body: data.body || 'MessMate Notification',
    icon: 'icons/Icon-192.png',
    badge: 'icons/Icon-192.png',
    data: data.data || {},
    tag: data.tag || 'messmate-notification',
    requireInteraction: data.requireInteraction || false,
  };

  event.waitUntil(
    self.registration.showNotification(data.title || 'MessMate', options)
  );
});

// Handle notification clicks
self.addEventListener('notificationclick', (event) => {
  console.log('[ServiceWorker] Notification clicked:', event.notification.tag);

  event.notification.close();

  // Open or focus window
  event.waitUntil(
    clients.matchAll({ type: 'window' }).then((clientList) => {
      // Check if window already open
      for (let i = 0; i < clientList.length; i++) {
        const client = clientList[i];
        if (client.url === '/' && 'focus' in client) {
          client.focus();
          return client;
        }
      }

      // Open new window
      if (clients.openWindow) {
        return clients.openWindow('/');
      }
    })
  );
});

// ============================================================
// BACKGROUND SYNC
// ============================================================

self.addEventListener('sync', (event) => {
  console.log('[ServiceWorker] Background sync:', event.tag);

  if (event.tag === 'sync-bookings') {
    event.waitUntil(syncBookings());
  } else if (event.tag === 'sync-offline-data') {
    event.waitUntil(syncOfflineData());
  }
});

async function syncBookings() {
  try {
    const cache = await caches.open('messmate-sync');
    const requests = await cache.keys();

    for (const request of requests) {
      try {
        const response = await fetch(request);
        if (response.ok) {
          // Success - remove from sync queue
          await cache.delete(request);
          console.log('[ServiceWorker] Synced:', request.url);
        }
      } catch (error) {
        console.warn('[ServiceWorker] Sync failed, will retry:', request.url);
      }
    }
  } catch (error) {
    console.error('[ServiceWorker] Sync error:', error);
  }
}

async function syncOfflineData() {
  // Similar to syncBookings but for other data types
  console.log('[ServiceWorker] Syncing offline data...');
}

// ============================================================
// MESSAGE HANDLING (from app)
// ============================================================

self.addEventListener('message', (event) => {
  const { type, payload } = event.data;

  if (type === 'CLEAR_CACHE') {
    caches.keys().then((cacheNames) => {
      Promise.all(cacheNames.map((cacheName) => caches.delete(cacheName)))
        .then(() => {
          event.ports[0].postMessage({ type: 'CACHE_CLEARED' });
        });
    });
  }

  if (type === 'GET_CACHE_SIZE') {
    estimateCacheSize().then((size) => {
      event.ports[0].postMessage({
        type: 'CACHE_SIZE',
        payload: { size },
      });
    });
  }

  if (type === 'QUEUE_OFFLINE_ACTION') {
    queueOfflineAction(payload).then(() => {
      event.ports[0].postMessage({ type: 'ACTION_QUEUED' });
    });
  }
});

async function estimateCacheSize() {
  let size = 0;
  const cacheNames = await caches.keys();

  for (const cacheName of cacheNames) {
    const cache = await caches.open(cacheName);
    const requests = await cache.keys();

    for (const request of requests) {
      const response = await cache.match(request);
      if (response) {
        const blob = await response.blob();
        size += blob.size;
      }
    }
  }

  return size;
}

async function queueOfflineAction(action) {
  const cache = await caches.open('messmate-sync');
  const request = new Request(action.url, {
    method: action.method || 'POST',
    headers: action.headers || {},
    body: action.body || undefined,
  });

  // Store for later sync
  await cache.put(request, new Response(JSON.stringify(action)));
}

console.log('[ServiceWorker] Service Worker loaded');
