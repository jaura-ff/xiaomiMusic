'use strict'
const $=s=>document.querySelector(s), all=s=>[...document.querySelectorAll(s)]
const icon=n=>'<svg class="ico" aria-hidden="true"><use href="./icons.svg#i'+n+'"/></svg>'
all('[data-icon]').forEach(i=>i.outerHTML=icon(i.dataset.icon))
const on=(s,f)=>$(s).onclick=f
const read=(k,def)=>{try{return JSON.parse(localStorage.getItem('br:'+k))??def}catch{return def}}
const save=(k,v)=>{try{localStorage.setItem('br:'+k,JSON.stringify(v))}catch{notify('浏览器未允许保存设置')}}
const modal=$('#modal'),body=$('#body'),toast=$('#toast'),audio=$('#audio'),q=$('#query')
let timer
function notify(text){
 clearTimeout(timer);(modal.open?modal:document.body).append(toast);toast.textContent=text;toast.hidden=false
 timer=setTimeout(()=>toast.hidden=true,3000)
}
function show(title,html){
 toast.hidden=true;$('#heading').textContent=title;body.innerHTML=html
 if(!modal.open)modal.showModal()
 modal.scrollTop=0
}
on('#close',()=>modal.close())
modal.onclick=e=>{if(e.target===modal){let r=modal.getBoundingClientRect();if(e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom)modal.close()}}
function tab(id){
 modal.close()
 all('main>section').forEach(el=>el.hidden=el.id!==id)
 all('[data-tab]').forEach(el=>{const ok=el.dataset.tab===id;el.classList.toggle('on',ok);el.setAttribute('aria-pressed',ok)})
 window.scrollTo(0,0)
}
all('[data-tab]').forEach(el=>el.onclick=()=>tab(el.dataset.tab))
tab('home')
const platforms=[
 ['网易云音乐','https://music.163.com/','#/search/m/?s=','&type=1','orpheus://',['music.163.com','163cn.tv']],
 ['QQ 音乐','https://y.qq.com/','n/ryqq/search?t=song&w=','','qqmusic://',['y.qq.com']],
 ['酷狗音乐','https://www.kugou.com/','yy/html/search.html#searchType=song&searchKey=','','kugouurl://',['kugou.com']]
]
let source=read('source',0),historyList=read('recent',[]),mode=false
function selectSource(idx){
 source=idx
 all('[data-source]').forEach((el,i)=>el.setAttribute('aria-pressed',i===idx))
 save('source',idx)
}
all('[data-source]').forEach((el,i)=>el.onclick=()=>selectSource(i))
selectSource(source)
function sharedLink(value){
 for(let token of value.match(/https:\/\/[^\s，。！？、<>「」【】“”"'（）]+/gi)||[]){
  try{
   token=token.replace(/[),.!;]+$/,'')
   if(/[:@\\]/.test(token.slice(8).split(/[/?#]/)[0]))continue
   const u=new URL(token)
   const idx=platforms.findIndex(p=>p[5].some(d=>u.hostname===d||u.hostname.endsWith('.'+d)))
   if(idx>=0&&!u.username&&!u.password&&!u.port)return {idx,u}
  }catch{}
 }
}
function updateSearch(){
 const v=q.value,link=sharedLink(v),has=/:\/\/|www\./i.test(v)
 $('#sources').hidden=has;$('#linkhint').hidden=!has
 $('#linkhint').textContent=link?platforms[link.idx][0]+' · '+link.u.hostname:'仅支持这三个音乐平台的 HTTPS 分享链接'
 $('#search button').textContent=link?'打开':'搜索'
 $('#launch').textContent=''
 $('#launch').innerHTML=icon('Smartphone')+(v.trim()&&!has?'复制关键词并打开 App':'打开音乐 App')
}
q.oninput=updateSearch
function historyView(){
 $('#recent').hidden=!historyList.length;$('#terms').replaceChildren()
 historyList.forEach(v=>{
  let b=document.createElement('button');b.textContent=v;b.onclick=()=>{q.value=v;updateSearch();q.focus()};$('#terms').append(b)
 })
}
on('#clear',()=>{historyList=[];save('recent',[]);historyView()});historyView()
function destination(){
 const v=q.value.trim(),link=sharedLink(v)
 if(link)return link.u.href
 if(/:\/\/|www\./i.test(v))return ''
 let [,base,path,end]=platforms[source]
 return v?base+path+encodeURIComponent(v)+end:base
}
function search(){
 const url=destination()
 if(!url)return notify('请检查分享链接的来源和格式')
 if(!navigator.onLine)return notify('联网后才能打开音乐平台')
 const term=q.value.trim()
 if(term&&!sharedLink(term)&&term.length<100){
  historyList=[term,...historyList.filter(v=>v!==term)].slice(0,8);save('recent',historyList);historyView()
 }
 audio.pause()
 window.open(url,'_blank','noopener,noreferrer')
}
$('#search').onsubmit=e=>{e.preventDefault();search()}
on('#launch',()=>{
 const url=destination()
 if(!url)return notify('请先检查分享链接')
 if(sharedLink(q.value))return search()
 const term=q.value.trim(),p=platforms[source]
 show('打开'+p[0],'<p id="copyStatus"></p><a class="primary" id="launchApp">打开 App</a><a class="line" id="launchWeb" target="_blank" rel="noopener noreferrer">使用网页版'+icon('ExternalLink')+'</a>')
 const message=$('#copyStatus')
 message.textContent='如未安装该 App 或浏览器限制跳转，请使用网页版。'
 if(term){
  message.textContent='请在音乐 App 内粘贴关键词搜索。'
  const failed=()=>message.textContent='请手动复制关键词后搜索 「'+term+'」'
  if(navigator.clipboard)navigator.clipboard.writeText(term).then(()=>message.textContent='已复制「'+term+'」，打开 App 后粘贴搜索。',failed)
  else failed()
 }
 $('#launchApp').href=p[4];$('#launchWeb').href=url
 body.querySelectorAll('a').forEach(a=>a.onclick=()=>audio.pause())
})
function switchMode(val){
 mode=val;$('#mode').setAttribute('aria-checked',mode)
 notify(mode?'已进入蓝调模式':'已退出蓝调模式')
}
on('#mode',()=>{switchMode(!mode);if(mode)commands()})
function commands(){
 show('蓝调口令','<p>使用 iPhone 键盘听写或输入口令。音箱不会自动转发语音。</p><form id="cmd"><input id="phrase" placeholder="输入或听写口令" aria-label="口令" required maxlength="150"><button class="primary">执行</button></form><div id="examples"></div>')
 for(let t of mode?['切换到网易云','切换到 QQ 音乐','切换到酷狗','搜索晴天','退出蓝调模式']:['小爱同学，蓝调模式。']){
  const b=document.createElement('button');b.className='line';b.textContent=t;b.onclick=()=>{$('#phrase').value=t;$('#phrase').focus()};$('#examples').append(b)
 }
 $('#cmd').onsubmit=e=>{
  e.preventDefault()
  let trim=s=>s.replace(/^[\s，,。.!！?？、：:]+|[\s，,。.!！?？、：:]+$/g,'')
  let str=trim(trim($('#phrase').value).replace(/^小爱同学/,'')),key=str.toLowerCase().replace(/[\s，,。.!！?？、：:]/g,'')
  if(['蓝调模式','蓝调模式切换到我的自研系统'].includes(key)){switchMode(true);commands();notify('已进入蓝调模式');return}
  if(key==='退出蓝调模式'){modal.close();switchMode(false);return}
  if(!mode)return notify('请先执行「蓝调模式」')
  let m=key.match(/^切换到?(网易云|qq|酷狗)(音乐)?$/)
  if(m){tab('home');selectSource(['网易云','qq','酷狗'].indexOf(m[1]));notify('已选择'+platforms[source][0]);return}
  if(str.startsWith('搜索')&&trim(str.slice(2))){tab('home');q.value=trim(str.slice(2));updateSearch();if(!/:\/\/|www\./i.test(q.value))search();return}
  notify('未识别口令，请参考下方示例')
 }
}
on('#command',commands)
function connect(){
 show('连接小米音箱','<ol><li>让音箱进入蓝牙配对模式。</li><li>在 iPhone「设置」中打开蓝牙，选择小米智能音箱 Pro 或对应设备名。</li><li>从控制中心确认音频输出，先调低音量，再播放试听曲。</li></ol><p>网页无法直接配对或读取蓝牙连接状态。</p><button class="primary" id="test">播放试听曲</button>')
 on('#test',()=>{modal.close();loadTrack(0,true)})
}
on('#connect',connect);on('#output',connect)
const scenes=['播放','暂停','上一首','下一首','轻声','日常'],bindings=read('bindings',[])
function scenesView(){
 $('#scenes').replaceChildren()
 scenes.forEach((name,i)=>{
  const btn=document.createElement('button');btn.innerHTML=icon(['Play','Pause','SkipBack','SkipForward','Volume1','Volume2'][i])+name+'<small></small>'
  btn.querySelector('small').textContent=bindings[i]||'未绑定'
  btn.onclick=()=>{if(!bindings[i])return bind(i);location.href='shortcuts://run-shortcut?name='+encodeURIComponent(bindings[i])}
  $('#scenes').append(btn)
 })
}
function bind(focus=0){
 show('绑定快捷指令','<p>填写已在手机上验证过的快捷指令完整名称。留空可取消绑定。</p><form id="binding">'+scenes.map(n=>'<label class="line">'+n+'<input placeholder="快捷指令名称" maxlength="120" autocomplete="off"></label>').join('')+'<button class="primary">保存</button></form>')
 const inputs=all('#binding input')
 inputs.forEach((el,i)=>el.value=bindings[i]||'');inputs[focus].focus()
 $('#binding').onsubmit=e=>{e.preventDefault();inputs.forEach((el,i)=>bindings[i]=el.value.trim());save('bindings',bindings);scenesView();modal.close();notify('已保存绑定')}
}
on('#bind',()=>bind());scenesView()
on('#settings',()=>{
 show('设置与帮助','<button id="install" class="line">添加到主屏幕'+icon('SquarePlus')+'</button><button class="line" id="help">连接音箱'+icon('Bluetooth')+'</button><button class="line" id="edit">绑定快捷指令'+icon('SlidersHorizontal')+'</button><button id="erase" class="line">清空搜索记录'+icon('Trash2')+'</button><p id="offline"></p><small>搜索与播放第三方歌曲需使用对应平台。歌曲、搜索记录和场景名称只保存在当前浏览器。</small>')
 $('#offline').textContent='离线页面 · '+cacheStatus
 on('#install',()=>show('添加到主屏幕','<ol><li>在 iPhone 的 Safari 打开本页，必要时登录。</li><li>轻点分享，选择「添加到主屏幕」。</li><li>开启「作为网页 App 打开」，轻点「添加」。首次从桌面打开时请保持联网。</li></ol><p>建议从主屏幕启动后再导入音乐。Safari 和独立网页 App 的存储可能分开。</p>'))
 on('#help',connect);on('#edit',()=>bind());on('#erase',()=>{$('#clear').click();notify('已清空搜索记录')})
})

const songs=[{id:'demo',name:'蓝色时分',artist:'BlueRoom · 试听曲'}]
let current=0,objectURL,repeat=false,random=false,db,cacheStatus='尚未缓存'
function fmt(t){return Number.isFinite(t)?Math.floor(t/60)+':'+String(Math.floor(t%60)).padStart(2,'0'):'0:00'}
function paintRange(r){r.style.setProperty('--pct',(100*r.value/r.max)+'%')}
function updateTime(){
 $('#length').textContent=fmt(audio.duration);$('#now').textContent=fmt(audio.currentTime)
 $('#progress').value=(audio.currentTime/audio.duration*1000)||0;paintRange($('#progress'))
}
audio.ontimeupdate=audio.ondurationchange=updateTime
$('#progress').oninput=e=>{if(audio.duration)audio.currentTime=e.target.value/1000*audio.duration;updateTime()}
function reflect(){
 const play=$('#play')
 play.innerHTML=icon(audio.paused?'Play':'Pause')
 play.setAttribute('aria-label',audio.paused?'播放':'暂停')
 renderLists()
}
audio.onpause=audio.onplay=reflect
function play(){
 audio.play().catch(e=>{if(e.name!=='AbortError')notify('无法播放，请点播放重试或换用 MP3、M4A 格式')})
}
function loadTrack(index,start){
 current=index
 const song=songs[index]
 if(!song.file)song.file=blueHour()
 audio.pause()
 if(objectURL)URL.revokeObjectURL(objectURL)
 objectURL=URL.createObjectURL(song.file)
 audio.src=objectURL
 $('#title').textContent=song.name;$('#artist').textContent=song.artist
 if('mediaSession' in navigator&&window.MediaMetadata){
  navigator.mediaSession.metadata=new MediaMetadata({title:song.name,artist:song.artist,artwork:[{src:new URL('icon-512.png',location.href).href,sizes:'512x512',type:'image/png'}]})
 }
 updateTime();reflect()
 if(start)play()
}
function toggle(){if(audio.paused)play();else audio.pause()}
function move(dir){
 const count=songs.length
 const offset=random&&count>1?1+Math.floor(Math.random()*(count-1)):dir
 loadTrack((current+offset+count)%count,true)
}
on('#play',toggle);on('#prev',()=>move(-1));on('#next',()=>move(1))
audio.onended=()=>{if(repeat)loadTrack(current,true);else if(random||current<songs.length-1)move(1);else reflect()}
function flags(){
 $('#cycle').innerHTML=icon(repeat?'Repeat1':'Repeat')
 $('#cycle').classList.toggle('selected',repeat)
 $('#cycle').setAttribute('aria-pressed',repeat)
 $('#cycle').setAttribute('aria-label','单曲循环')
 $('#shuffle').classList.toggle('selected',random)
 $('#shuffle').setAttribute('aria-pressed',random)
 notify(random?'随机播放':repeat?'单曲循环':'顺序播放')
}
on('#cycle',()=>{repeat=!repeat;random=false;flags()})
on('#shuffle',()=>{random=!random;repeat=false;flags()})
function volume(){
 $('#sound').innerHTML=icon(audio.muted||!audio.volume?'VolumeX':'Volume2')
 $('#sound').setAttribute('aria-label',audio.muted?'取消静音':'静音')
 $('#volume').value=audio.muted?0:audio.volume*100;paintRange($('#volume'))
}
on('#sound',()=>{audio.muted=!audio.muted;volume()})
$('#volume').oninput=e=>{audio.muted=false;audio.volume=Number(e.target.value)/100;volume()}
try{audio.volume=.75}catch{}volume()
if('mediaSession'in navigator){
 for(const [key,fn] of Object.entries({previoustrack:()=>move(-1),nexttrack:()=>move(1),play,pause:()=>audio.pause()})){
  try{navigator.mediaSession.setActionHandler(key,fn)}catch{}
 }
}
function renderLists(){
 for(let list of all('#tracks,#queueItems')){
  list.replaceChildren()
  songs.forEach((s,i)=>{
   const row=document.createElement('div');row.className='track'
   const b=document.createElement('button')
   b.innerHTML=icon(i===current&&!audio.paused?'Pause':'Play')+'<span></span>'
   b.querySelector('span').textContent=s.name
   if(i===current)b.classList.add('selected')
   b.onclick=()=>i===current?toggle():loadTrack(i,true)
   row.append(b)
   let sub=document.createElement('small');sub.textContent=s.artist;row.append(sub)
   if(i>0){
    const del=document.createElement('button');del.className='round';del.setAttribute('aria-label','移除 '+s.name);del.innerHTML=icon('Trash2')
    del.onclick=async()=>{
     if(!confirm('从本地音乐移除「'+s.name+'」？原文件将保留。'))return
     if(db)try{await writeSong('delete',s.id)}catch{return notify('移除失败，请重新尝试')}
     let position=songs.indexOf(s);if(position<1)return
     songs.splice(position,1)
     if(position===current)loadTrack(0,false)
     else if(position<current)current--
     renderLists()
    }
    row.append(del)
   }
   list.append(row)
  })
 }
}
function queue(){
 show('播放列表','<div id="queueItems"></div><button id="more" class="primary">导入音乐</button>')
 renderLists();on('#more',()=>$('#files').click())
}
on('#queue',queue);on('#trackInfo',queue)
all('[data-import]').forEach(b=>b.onclick=()=>$('#files').click())
function writeSong(method,value){
 return new Promise((res,rej)=>{
  const tx=db.transaction('music','readwrite')
  tx.oncomplete=res;tx.onabort=tx.onerror=rej
  tx.objectStore('music')[method](value)
 })
}
const ready=new Promise(resolve=>{
 try{
  let request=indexedDB.open('blue-room',1)
  request.onupgradeneeded=()=>request.result.createObjectStore('music',{keyPath:'id'})
  request.onerror=request.onblocked=()=>resolve()
  request.onsuccess=()=>{
   db=request.result
   const list=db.transaction('music').objectStore('music').getAll()
   list.onerror=()=>resolve()
   list.onsuccess=()=>{songs.push(...list.result.sort((a,b)=>a.order-b.order));renderLists();resolve()}
  }
 }catch{resolve()}
})
$('#files').onchange=async e=>{
 const files=Array.from(e.target.files);e.target.value=''
 await ready
 let first=null,temp=false,skipped=0
 for(const f of files){
  if(!f.size||(!f.type.startsWith('audio/')&&!/\.(mp3|m4a|flac|wav|ogg|aac)$/i.test(f.name))){skipped++;continue}
  const id=[f.name,f.size,f.lastModified].join('/')
  const prior=songs.find(s=>s.id===id)
  if(prior){first??=prior;continue}
  const s={name:f.name.replace(/\.[^.]+$/,'')||f.name,id,file:f,artist:'本地音乐',order:Date.now()+songs.length/10000}
  songs.push(s);first??=s
  try{await writeSong('put',s)}catch{temp=true;s.artist='仅本次可用'}
 }
 if(first){tab('library');loadTrack(songs.indexOf(first),false)}
 if(temp)notify('存储空间不足或访问受限，部分歌曲仅本次可用')
 else if(skipped)notify('已跳过空文件或非音频文件')
 else if(first)notify('歌曲已就绪，点播放即可试听')
}
loadTrack(0,false)
if('serviceWorker' in navigator){
 navigator.serviceWorker.register('./sw.js').then(()=>navigator.serviceWorker.ready).then(()=>cacheStatus='已就绪').catch(()=>cacheStatus='缓存失败，请联网重新打开')
}
