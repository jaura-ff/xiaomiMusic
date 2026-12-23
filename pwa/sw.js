const prefix='blueroom-'+self.registration.scope+'-', cacheKey=prefix+'2'
const urls=['./','./style.css','./art.js','./music.js','./app.js','./icons.svg','./folder.webp','./speaker.webp','./mic.webp','./manifest.webmanifest','./icon-180.png','./icon-192.png','./icon-512.png'].map(s=>new URL(s,self.registration.scope).href)
self.addEventListener('install',e=>e.waitUntil((async()=>{
 const cache=await caches.open(cacheKey)
 await Promise.all(urls.map(async url=>{
  const response=await fetch(url,{cache:'reload'})
  if(!response.ok||response.redirected||(!url.endsWith('/')&&!url.endsWith('.html')&&response.headers.get('content-type')?.includes('text/html')))throw Error('Invalid asset')
  await cache.put(url,response)
 }))
 await self.skipWaiting()
})()))
self.addEventListener('activate',e=>e.waitUntil((async()=>{
 for(let k of await caches.keys())if(k.startsWith(prefix)&&k!==cacheKey)await caches.delete(k)
 await self.clients.claim()
})()))
self.addEventListener('fetch',e=>{
 const r=e.request
 if(r.method!=='GET'||!urls.includes(r.url))return
 e.respondWith((async()=>{
  const cache=await caches.open(cacheKey)
  return (await cache.match(r))||fetch(r)
 })())
})
