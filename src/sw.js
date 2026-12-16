/* Offline-Speicher: Seite und Bibliotheken sofort, Bilder und Tonaufnahmen im Hintergrund vorladen,
   damit das Spiel in Funklöchern der Altstadt weiterläuft. Die Liste ASSETS füllt build.py. */
const CACHE = "akte1475-v2";
const CORE = ["./", "index.html", "manifest.webmanifest"];
const ASSETS = [/*ASSETS*/];
self.addEventListener("install", e => {
  self.skipWaiting();
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(CORE).catch(() => {}).then(() => {
    /* Rest einzeln, ein fehlendes Bild bricht nichts ab */
    Promise.all(ASSETS.map(u => c.match(u).then(hit => hit || c.add(u).catch(() => {}))));
  })));
});
self.addEventListener("activate", e => { e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k))))); self.clients.claim(); });
self.addEventListener("fetch", e => {
  const u = new URL(e.request.url);
  if (e.request.method !== "GET" || u.origin !== location.origin) return;
  if (/\/(img|audio|vendor)\//.test(u.pathname)) {   /* ändert sich selten: zuerst aus dem Speicher */
    e.respondWith(caches.match(e.request).then(hit => hit || fetch(e.request).then(r => { if (r.ok) { const c = r.clone(); caches.open(CACHE).then(x => x.put(e.request, c)); } return r; })));
    return;
  }
  e.respondWith(fetch(e.request).then(r => { const c = r.clone(); caches.open(CACHE).then(x => x.put(e.request, c)); return r; }).catch(() => caches.match(e.request)));
});
