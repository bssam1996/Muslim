// This worker has its own /prayer-push/ scope. Resolve links and assets from
// the script directory so that notifications still open the main app.
const appUrl = new URL('./', self.location.href).href;

self.addEventListener('install', (event) => event.waitUntil(self.skipWaiting()));
self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));

self.addEventListener('push', (event) => {
  if (!event.data) return;
  const alert = event.data.json();
  event.waitUntil(self.registration.showNotification(alert.title, {
    body: alert.body,
    tag: alert.tag,
    icon: new URL('icons/Icon-192.png', appUrl).href,
  }));
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  event.waitUntil((async () => {
    const windows = await self.clients.matchAll({type: 'window', includeUncontrolled: true});
    const existing = windows.find((client) => client.url.startsWith(appUrl));
    if (existing) {
      await existing.navigate(appUrl);
      return existing.focus();
    }
    return self.clients.openWindow(appUrl);
  })());
});
