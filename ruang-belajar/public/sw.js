var C="rb-v1",A=["./","index.html","manifest.webmanifest","icon-192.png"];
self.addEventListener("install",function(e){e.waitUntil(caches.open(C).then(function(c){return c.addAll(A)}));self.skipWaiting()});
self.addEventListener("activate",function(e){e.waitUntil(caches.keys().then(function(k){return Promise.all(k.filter(function(x){return x!=C}).map(function(x){return caches.delete(x)}))}));self.clients.claim()});
self.addEventListener("fetch",function(e){if(e.request.method!="GET")return;if(new URL(e.request.url).origin!=location.origin)return;
 e.respondWith(fetch(e.request).then(function(r){var cp=r.clone();caches.open(C).then(function(c){c.put(e.request,cp)});return r}).catch(function(){return caches.match(e.request)}))});
self.addEventListener("notificationclick",function(e){e.notification.close();e.waitUntil(clients.openWindow("./"))});
self.addEventListener("push",function(e){var d={};try{d=e.data.json()}catch(x){d={title:"Ruang Belajar",body:e.data?e.data.text():""}}
 e.waitUntil(self.registration.showNotification(d.title||"Ruang Belajar",{body:d.body||"",icon:"icon-192.png",badge:"icon-192.png",tag:d.tag}))});
