/* Cache only versioned game binaries inside this game's own URL scope. */
const prefix='armor-assets:'+self.registration.scope+':';
const cacheName=prefix+'local-v1';
const relativePaths=new Set([
 'build/armor-hero-web-0.135.10.swf',
 '手机版/web/assets/armor-mobile-web-0.1.11.swf',
 'build/armor-hero-web-0.135.9.swf',
 '手机版/web/assets/armor-mobile-web-0.1.10.swf',
 'build/armor-hero-web-0.135.8.swf',
 '手机版/web/assets/armor-mobile-web-0.1.9.swf',
 'build/armor-hero-web-0.135.7.swf',
 '手机版/web/assets/armor-mobile-web-0.1.8.swf',
 'build/armor-hero-web-0.135.6.swf',
 '手机版/web/assets/armor-mobile-web-0.1.7.swf',
 'build/armor-hero-web-0.135.5.swf',
 '手机版/web/assets/armor-mobile-web-0.1.6.swf',
 'build/armor-hero-web-0.135.4.swf',
 '手机版/web/assets/armor-mobile-web-0.1.5.swf',
 'build/armor-hero-web-0.135.3-r2.swf',
 'build/armor-hero-web-0.135.3-tap-ads.swf',
 '手机版/web/assets/armor-mobile-web-0.1.4-r2.swf',
 '手机版/web/assets/armor-mobile-web-0.1.4-tap-ads.swf',
 '手机版/web/engine/ruffle.wasm',
 'runtime/ruffle/72a20ef1c0b8ceb37720.wasm',
 'runtime/ruffle/826bb0938097485a2c9d.wasm'
]);
function cacheKey(request){
 if(request.method!=='GET'||request.headers.has('range'))return null;
 const url=new URL(request.url),scope=new URL(self.registration.scope);
 let relative;
 if(url.origin===scope.origin&&url.pathname.startsWith(scope.pathname))relative=url.pathname.slice(scope.pathname.length);
 else return null;
 try{if(!relativePaths.has(decodeURIComponent(relative)))return null;}catch{return null;}
 return new URL(relative+url.search,scope).href;
}
self.addEventListener('install',event=>event.waitUntil(self.skipWaiting()));
self.addEventListener('activate',event=>event.waitUntil((async()=>{
 for(const key of await caches.keys())if(key.startsWith(prefix)&&key!==cacheName)await caches.delete(key);
 await self.clients.claim();
})()));
self.addEventListener('fetch',event=>{
 const key=cacheKey(event.request);if(!key)return;
 let save=Promise.resolve();
 const responsePromise=(async()=>{
  let cache;try{cache=await caches.open(cacheName);const hit=await cache.match(key);if(hit)return hit;}catch{}
  const response=await fetch(event.request);
  // A failed or quota-limited cache write must never prevent the game loading.
  if(cache&&response.ok){save=cache.put(key,response.clone()).catch(()=>{});}
  return response;
 })();
 event.respondWith(responsePromise);
 event.waitUntil(responsePromise.then(()=>save).catch(()=>{}));
});
