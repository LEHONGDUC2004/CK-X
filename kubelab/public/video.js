(()=>{
 const button=document.getElementById('watchCourse'), article=document.querySelector('#paper article')
 const panel=document.createElement('section')
 panel.id='academy';panel.hidden=true
 panel.innerHTML=`
 <div class="acList">
  <div class="acHead"><strong>Nội dung khóa học</strong><span class="acCount"></span>
   <div class="acSources"><button class="acOnline">Google Drive</button><button class="acDisk">Trên máy</button></div>
   <progress value="0" max="1"></progress>
   <input type="search" placeholder="Tìm bài học, chương…" aria-label="Tìm video">
  </div>
  <div class="acChapters"></div>
 </div>
 <div class="acCenter">
  <div class="acRow"><b class="acChapter"></b><button class="acBack">← Trở về lab</button></div>
  <div class="acCloud" hidden><a target="_blank" rel="noopener noreferrer">Mở trên Drive ↗</a> · Nếu bị chặn, đăng nhập tài khoản có quyền xem.</div>
  <video controls playsinline preload="metadata"></video>
  <div class="acError" role="status"></div>
  <h2></h2>
  <div class="acRow acActions"><button class="acPrev">← Bài trước</button><button class="acNext">Bài sau →</button>
   <select aria-label="Tốc độ phát"><option>0.75×</option><option selected>1×</option><option>1.25×</option><option>1.5×</option><option>1.75×</option><option>2×</option></select>
   <button class="acDone"></button></div>
 </div>
 <div class="acSide">
  <div class="acRow"><strong>Ghi chú của tôi</strong><button class="acStamp" title="Chèn thời điểm đang xem">＋ 00:00</button></div>
  <textarea aria-label="Ghi chú video" placeholder="Ghi lại ý chính, câu lệnh hoặc điều cần thử…"></textarea>
  <small class="acSave"></small>
  <div class="acLinks"></div>
  <strong>Thực hành liên quan</strong>
  <div class="acLabs"></div>
 </div>`
 document.body.append(panel)
 const $=s=>panel.querySelector(s),movie=$('video'),note=$('textarea'),search=$('input')
 const labs=Object.entries(teacher.theory).flatMap(([mode,rows])=>rows.map(([stamp,title],i)=>({mode,stamp,title,n:i+1})))
 const get=(key,fallback='')=>{try{return localStorage.getItem('cka.video.'+key)??fallback}catch{return fallback}}
 function put(key,val){
  try{localStorage.setItem('cka.video.'+key,val);return true}
  catch{$('.acSave').textContent='Không lưu được. Kiểm tra bộ nhớ trình duyệt.';return false}
 }
 const clock=t=>[Math.floor(t/60),Math.floor(t%60)].map(x=>String(x).padStart(2,'0')).join(':')
 const secs=s=>s.split(':').reduce((a,b)=>60*a+Number(b),0)
 const make=(tag,label,parent)=>{const el=document.createElement(tag);el.textContent=label;parent.append(el);return el}
 let items=[],active=null,seq=0,lastSave=0,loaded=false
 const done=id=>get('done.'+id)==='1'
 function progress(){
  const count=items.filter(x=>done(x.id)).length
  $('.acCount').textContent=count+' / '+items.length+' bài hoàn thành'
  $('progress').max=items.length||1;$('progress').value=count
  $('.acDone').textContent=done(active)?'✓ Đã học xong':'Đánh dấu đã học'
  $('.acDone').setAttribute('aria-pressed',done(active))
  panel.querySelectorAll('[data-vid]').forEach(el=>{
   const id=el.dataset.vid
   el.firstChild.textContent=done(id)?'✓':active===id?'▶':'○'
   el.classList.toggle('finished',done(id))
  })
 }
 function list(){
  const container=$('.acChapters'),q=search.value.trim().toLowerCase()
  container.replaceChildren()
  for(const chapter of new Set(items.map(x=>x.chapter))){
   const rows=items.filter(x=>x.chapter===chapter&&(chapter+' '+x.id+' '+x.title).toLowerCase().includes(q))
   if(!rows.length)continue
   if(!q&&chapter.startsWith('17.')&&!items.some(x=>x.chapter.startsWith('16.'))){
    const info=make('p','16. Lightning Labs · HTML',container)
    info.style.paddingInline='18px'
   }
   const group=make('details','',container)
   group.open=!!q||rows.some(x=>x.id===active)
   make('summary',chapter,group)
   for(const row of rows){
    const btn=make('button','',group)
    btn.dataset.vid=row.id
    btn.setAttribute('aria-current',String(active===row.id))
    make('span','',btn);make('span',row.id.slice(3)+'. '+row.title,btn)
    btn.onclick=()=>play(row)
   }
  }
  if(!container.childElementCount)make('p','Không tìm thấy video.',container)
  progress()
  if(!q)container.querySelector('[aria-current=true]')?.scrollIntoView({block:'nearest'})
 }
 function save(){
  if(loaded&&active&&movie.currentTime>0)put(active,movie.ended?0:Math.floor(movie.currentTime))
 }
 let online=false
 // Narration uses the Vietnamese captions as a clock, independently of visible subtitles.
 const dubBar=document.createElement('div')
 dubBar.className='acRow acDub';dubBar.hidden=true
 dubBar.innerHTML=`<label>Âm thanh <select aria-label="Âm thanh"><option value="vi">Tiếng Việt · AI</option><option value="original">Tiếng Anh gốc</option></select></label>
 <label>Phụ đề <select aria-label="Phụ đề"><option value="en">Tiếng Anh</option><option value="vi">Tiếng Việt</option><option value="both">Song ngữ</option><option value="off">Tắt</option></select></label>
 <small role="status"></small>`
 $('.acActions').after(dubBar)
 const [sound,captions]=dubBar.querySelectorAll('select'),status=dubBar.querySelector('small')
 const voice=new Audio()
 let vi,tracks=[],current=-1,session=0,usingDub=false,trackOK=true,priorMute=false
 const warm=new Map()
 function stopSpeech(){
  voice.pause();current=-1
  if(usingDub)status.textContent=''
 }
 function clearSpeech(){
  session++;stopSpeech()
  voice.removeAttribute('src');voice.load()
  for(const el of warm.values()){el.removeAttribute('src');el.load()}
  warm.clear()
  if(usingDub)movie.muted=priorMute
  usingDub=false;vi=null;tracks=[];dubBar.hidden=true
 }
 function failedVoice(){
  if(!usingDub)return
  stopSpeech();usingDub=false;movie.muted=priorMute
  sound.value='original'
  status.textContent='Chưa phát được giọng Việt. Đang dùng tiếng gốc.'
 }
 function syncVoice(){
  if(!usingDub||!vi?.cues||movie.paused||movie.seeking||movie.ended||movie.readyState<3)return
  const cues=vi.cues,t=movie.currentTime
  let lo=0,hi=cues.length
  while(lo<hi){const mid=(lo+hi)>>1;if(cues[mid].startTime<=t)lo=mid+1;else hi=mid}
  const i=lo-1,c=cues[i]
  if(i===current&&i>=0)return
  if(!c||c.endTime<=t||c.endTime-t<0.15)return
  stopSpeech();current=i
  const epoch=session
  const url=n=>'/video/speech/'+active+'/'+n
  status.textContent='Đang chuẩn bị giọng đọc…'
  voice.onloadedmetadata=()=>{
   if(current!==i||epoch!==session||!usingDub)return
   const duration=Math.max(.25,(cues[i+1]?.startTime??c.endTime)-c.startTime)
   const scale=Math.max(.94,Math.min(1.42,voice.duration/duration))
   const offset=Math.max(0,movie.currentTime-c.startTime)
   voice.playbackRate=Math.max(.6,Math.min(2.25,scale*movie.playbackRate))
   if(offset>.45)voice.currentTime=Math.min(voice.duration,offset*scale)
  }
  voice.onplaying=()=>{if(current===i)status.textContent=''}
  voice.onerror=()=>{if(current===i&&epoch===session)failedVoice()}
  voice.src=url(i)
  voice.volume=movie.volume
  voice.play().catch(err=>{if(err.name!=='AbortError'&&epoch===session&&current===i)failedVoice()})
  for(const n of warm.keys())if(n<=i||n>i+3)warm.delete(n)
  for(let n=i+1;n<=i+3&&n<cues.length;n++)if(!warm.has(n)){
   const el=new Audio();el.preload='auto';el.src=url(n);warm.set(n,el)
  }
 }
 function setTracks(){
  for(const el of tracks){
   const show=captions.value===el.srclang||captions.value==='both'
   el.track.mode=show?'showing':'hidden'
  }
 }
 function setVoice(){
  stopSpeech()
  if(!usingDub)priorMute=movie.muted
  usingDub=sound.value==='vi'&&!!vi&&trackOK
  movie.muted=usingDub||priorMute
  status.textContent=vi&&trackOK?'':'Bài này thiếu phụ đề Việt. Đang dùng tiếng gốc.'
  setTracks();syncVoice()
 }
 function initSpeech(){
  const epoch=session
  tracks=Array.from(movie.querySelectorAll('track'))
  vi=tracks.find(el=>el.srclang==='vi')?.track
  trackOK=true
  dubBar.hidden=false
  sound.options[0].disabled=!vi
  sound.value=vi?get('voice','vi'):'original'
  for(const opt of captions.options)opt.disabled=opt.value==='both'?tracks.length<2:opt.value!=='off'&&!tracks.some(el=>el.srclang===opt.value)
  captions.value=get('subtitle','en')
  if(!captions.selectedOptions.length||captions.selectedOptions[0].disabled)captions.value=tracks[0]?.srclang||'off'
  for(const el of tracks){
   el.onload=()=>{if(epoch===session)syncVoice()}
   el.onerror=()=>{if(epoch===session&&el.srclang==='vi'){trackOK=false;sound.value='original';setVoice()}}
  }
  setVoice()
 }
 sound.onchange=()=>{put('voice',sound.value);setVoice()}
 captions.onchange=()=>{put('subtitle',captions.value);setTracks()}
 for(const event of ['timeupdate','playing'])movie.addEventListener(event,syncVoice)
 for(const event of ['pause','waiting','seeking','ended'])movie.addEventListener(event,stopSpeech)
 movie.addEventListener('ratechange',()=>{if(!movie.paused){stopSpeech();syncVoice()}})
 movie.addEventListener('volumechange',()=>{
  voice.volume=movie.volume
  if(usingDub&&!movie.muted){priorMute=false;sound.value='original';sound.onchange()}
 })
 function reset(){
  clearSpeech()
  $('.acFrame')?.remove()
  save();loaded=false;active=null;movie.onloadedmetadata=null
  movie.pause();movie.removeAttribute('src');movie.replaceChildren();movie.load()
 }
 function hide(){
  if(panel.hidden)return
  seq++;reset();panel.hidden=true;document.body.classList.remove('watching')
  document.querySelector('main').inert=false
  button.setAttribute('aria-expanded','false')
  window.dispatchEvent(new Event('resize'))
 }
 function links(){
  const box=$('.acLinks');box.replaceChildren()
  if(online)return
  for(const t of new Set(note.value.match(/\b\d{2,3}:[0-5]\d\b/g)||[])){
   make('button',t,box).onclick=()=>{movie.currentTime=secs(t);movie.play().catch(()=>{})}
  }
 }
 function related(){
  const box=$('.acLabs');box.replaceChildren()
  for(const lab of labs.filter(x=>x.stamp.startsWith(active+' '))){
   const row=make('div','',box),time=lab.stamp.slice(6)
   make('small',(lab.mode==='k'?'K3s':'kubeadm')+' · Lab '+lab.n,row)
   make('b',lab.title,row)
   if(online)make('small','Mốc '+time+' · ',row)
   else make('button','▷ '+time,row).onclick=()=>{movie.currentTime=secs(time);movie.play().catch(()=>{})}
   make('button','Mở lab →',row).onclick=()=>{hide();teacher.go(lab.mode+lab.n)}
  }
  if(!box.childElementCount)make('p','Bài này chưa có lab gắn trực tiếp.',box)
 }
 function play(row,at){
  if(!row)return
  reset();active=row.id;put('last',active);search.value=''
  $('.acError').textContent=''
  $('.acChapter').textContent=row.chapter
  $('h2').textContent=row.id+' · '+row.title
  $('.acPrev').disabled=row===items[0];$('.acNext').disabled=row===items.at(-1)
  note.disabled=false;note.value=get('note.'+active)
  $('.acSave').textContent='Lưu riêng từng video trên trình duyệt này'
  links();related();list()
  $('.acSide').scrollTop=0
  if(online){
   const url='https://drive.google.com/file/d/'+row.driveId
   $('.acCloud a').href=url+'/view'
   const frame=document.createElement('iframe')
   frame.className='acFrame';frame.title=row.title;frame.allowFullscreen=true
   frame.referrerPolicy='no-referrer';frame.src=url+'/preview'
   movie.after(frame)
   if(at!=null)$('.acError').textContent='Tua đến '+clock(at)+' trong trình phát Drive.'
   return
  }
  const position=at??Number(get(active))
  movie.onloadedmetadata=async()=>{
   if(active!==row.id)return
   if(position>0&&position<movie.duration)movie.currentTime=position
   loaded=true
   movie.playbackRate=Number(get('rate','1'))
   const epoch=session
   if(usingDub){
    status.textContent='Đang chuẩn bị giọng đọc…'
    try{
     const cue=Array.from(vi.cues||[]).findIndex(x=>x.endTime>movie.currentTime)
     const res=await fetch('/video/speech/'+active+'/'+Math.max(0,cue),{signal:AbortSignal.timeout(20000)})
     if(!res.ok)throw Error()
     await res.arrayBuffer()
     if(epoch===session&&usingDub)status.textContent=''
    }catch{if(epoch===session)failedVoice()}
   }
   if(epoch===session)movie.play().catch(()=>{})
  }
  movie.src='/video/'+active
  for(const lang of row.subs){
   const track=document.createElement('track')
   track.kind='subtitles';track.srclang=lang;track.label=lang==='vi'?'Tiếng Việt':'English'
   track.default=lang==='en';track.src='/video/'+active+'/'+lang;movie.append(track)
  }
  initSpeech()
 }
 async function open(target,preferred){
  const ticket=++seq
  reset();items=[];note.disabled=true;search.value=''
  panel.hidden=false;button.setAttribute('aria-expanded','true')
  document.body.classList.remove('drawer','wide','terminal')
  document.body.classList.add('watching');document.querySelector('main').inert=true
  $('.acChapters').replaceChildren();$('.acLinks').replaceChildren();$('.acLabs').replaceChildren()
  $('.acCount').textContent='';$('progress').value=0;$('h2').textContent='';note.value=''
  $('.acChapter').textContent='';$('.acSave').textContent=''
  $('.acError').textContent='Đang mở thư viện…'
  const initial=preferred||get('source','disk')
  for(const source of preferred?[initial]:[initial,initial==='disk'?'drive':'disk']){
   if(seq!==ticket)return
   const cloud=source==='drive'
   movie.hidden=true;$('.acCloud').hidden=true;$('.acActions').hidden=true;$('.acStamp').hidden=true
   $('.acOnline').setAttribute('aria-pressed',cloud)
   $('.acDisk').setAttribute('aria-pressed',!cloud)
   try{
    const res=await fetch(cloud?'/video/drive':'/video')
    if(!res.ok)continue
    const rows=await res.json()
    if(seq!==ticket)return
    if(!Array.isArray(rows)||!rows.length||cloud&&rows.some(x=>!/^[-_a-zA-Z0-9]{20,100}$/.test(x.driveId)))continue
    online=cloud;items=rows;put('source',source)
    movie.hidden=cloud;$('.acCloud').hidden=!cloud;$('.acActions').hidden=false
    $('.acStamp').hidden=cloud;$('select').hidden=cloud
    const id=target?.slice(0,5)||get('last')||article.querySelector('[data-stamp]')?.dataset.stamp.slice(0,5)
    play(items.find(x=>x.id===id)||items[0],target?secs(target.slice(6)):undefined)
    return
   }catch{}
  }
  if(seq===ticket)$('.acError').textContent='Không mở được nguồn này. Hãy chọn Google Drive hoặc kiểm tra thư mục video trên máy.'
 }
 $('.acOnline').onclick=()=>open(null,'drive')
 $('.acDisk').onclick=()=>open(null,'disk')
 movie.onerror=()=>{if(active)$('.acError').textContent='Không phát được video. Kiểm tra Google Drive rồi chọn lại bài.'}
 movie.onpause=save
 window.addEventListener('pagehide',save)
 movie.ontimeupdate=()=>{
  $('.acStamp').textContent='＋ '+clock(movie.currentTime)
  if(Date.now()-lastSave>4000){save();lastSave=Date.now()}
 }
 movie.onended=()=>{if(loaded){put('done.'+active,1);save();progress()}}
 $('select').onchange=()=>{movie.playbackRate=parseFloat($('select').value)}
 movie.onratechange=()=>{
  if(!loaded)return
  put('rate',movie.playbackRate)
  $('select').value=movie.playbackRate+'×'
 }
 note.oninput=()=>{
  if(!active)return
  if(put('note.'+active,note.value))$('.acSave').textContent='Đã lưu trên trình duyệt này'
  links()
 }
 $('.acStamp').onclick=()=>{
  if(!loaded)return
  note.setRangeText((note.selectionStart?'\n':'')+clock(movie.currentTime)+' ',note.selectionStart,note.selectionEnd,'end')
  note.focus();note.oninput()
 }
 $('.acDone').onclick=()=>{if(active){put('done.'+active,done(active)?0:1);progress()}}
 search.oninput=list
 $('.acNext').onclick=()=>play(items[items.findIndex(x=>x.id===active)+1])
 $('.acPrev').onclick=()=>play(items[items.findIndex(x=>x.id===active)-1])
 $('.acBack').onclick=hide
 button.onclick=()=>panel.hidden?open():hide()
 document.addEventListener('click',event=>{
  const trigger=event.target.closest('[data-stamp]')
  if(trigger&&!button.hidden){trigger.closest('dialog')?.close();open(trigger.dataset.stamp)}
  if(!panel.hidden&&event.target.closest('header button,header a')&&!button.contains(event.target))hide()
 },true)
 function update(){
  button.hidden=!article.querySelector('[data-stamp]')
  if(button.hidden)hide()
 }
 button.setAttribute('aria-controls',panel.id)
 new MutationObserver(update).observe(article,{childList:true,subtree:true})
 update()
})()
