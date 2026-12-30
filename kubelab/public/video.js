(()=>{
 const button=document.getElementById('watchCourse'), article=document.querySelector('#paper article')
 const panel=document.createElement('section')
 panel.id='academy';panel.hidden=true
 panel.innerHTML=`
 <div class="acList">
  <div class="acHead"><strong>Nội dung khóa học</strong><span class="acCount"></span>
   <div class="acSources"><button class="acOnline">Google Drive</button><button class="acDisk">Trên máy</button></div>
   <progress value="0" max="1"></progress>
   <button class="acHistory" hidden></button>
   <input type="search" placeholder="Tìm bài học, chương…" aria-label="Tìm video">
  </div>
  <div class="acChapters"></div>
 </div>
 <div class="acCenter">
  <div class="acRow"><b class="acChapter"></b><div class="acTopBtns"><button class="acSumBtn" type="button" title="Xem tóm tắt ý cần nhớ và lưu vào Ghi chú">📝 Tóm tắt</button><button class="acWide" type="button" aria-pressed="false" title="Ẩn/hiện hai cột bên để xem video rộng hơn">Mở rộng</button><button class="acBack">← Trở về lab</button></div></div>
  <div class="acCloud" hidden><a target="_blank" rel="noopener noreferrer">Mở trên Drive ↗</a> · Tắt tiếng trong video Drive rồi bật <b>Phát thuyết minh</b> bên dưới để nghe tiếng Việt.</div>
  <div class="acDriveDub" hidden>
   <div class="acDriveRow">
    <button type="button" class="acDrivePlay" aria-pressed="false">▶ Phát thuyết minh</button>
    <button type="button" class="acDriveBack" title="Lùi thuyết minh 5 giây">−5s</button>
    <button type="button" class="acDriveFwd" title="Tua thuyết minh 5 giây">+5s</button>
    <input type="range" class="acDriveSeek" min="0" max="100" step="0.5" value="0" aria-label="Mốc thời gian thuyết minh">
    <span class="acDriveTime">00:00 / 00:00</span>
   </div>
   <div class="acDriveRow">
    <label>Giọng <select class="acDriveVoice" aria-label="Giọng thuyết minh Drive"><option value="trucly">Nữ · Trúc Ly (Bắc · Chuẩn AI)</option><option value="thuydung">Nữ · Thùy Dung (Nam · Dịu nhẹ)</option><option value="haidang">Nam · Hải Đăng (Bắc · Tự nhiên)</option><option value="base">Piper · Nhẹ</option></select></label>
    <label>Tốc độ <select class="acDriveRate" aria-label="Tốc độ thuyết minh Drive"><option value="0.75">0.75×</option><option value="1" selected>1×</option><option value="1.25">1.25×</option><option value="1.5">1.5×</option><option value="1.75">1.75×</option><option value="2">2×</option></select></label>
    <label>Phụ đề <select class="acDriveCapMode" aria-label="Phụ đề Drive"><option value="en">Tiếng Anh</option><option value="vi">Tiếng Việt</option><option value="both">Song ngữ</option><option value="off">Tắt</option></select></label>
    <small class="acDriveStat" role="status"></small>
   </div>
  </div>
  <div class="acPlayer"><video controls playsinline preload="metadata"></video></div>
  <div class="acDriveCap" hidden><div class="capEn"></div><div class="capVi"></div></div>
  <div class="acAutoNext" hidden><span></span><div class="acAutoBtns"><button class="acAutoGo" type="button">Chuyển ngay →</button><button class="acAutoStop" type="button">Hủy</button></div></div>
  <div class="acError" role="status"></div>
  <h2></h2>
  <div class="acRow acActions"><button class="acPrev">← Bài trước</button><button class="acNext">Bài sau →</button>
   <select aria-label="Tốc độ phát"><option>0.75×</option><option selected>1×</option><option>1.25×</option><option>1.5×</option><option>1.75×</option><option>2×</option></select>
   <label class="acAutoToggle"><input type="checkbox" checked>Tự chuyển (5s)</label>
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
 const sumDialog=document.createElement('dialog')
 sumDialog.id='acSummary'
 sumDialog.setAttribute('aria-label','Tóm tắt video cần nhớ')
 document.body.append(sumDialog)
 const sumCache=new Map()
 async function fetchSummary(id){
  if(!id)return null
  if(sumCache.has(id))return sumCache.get(id)
  try{
   const r=await fetch('/video/summary/'+id)
   if(!r.ok)return null
   const data=await r.json()
   sumCache.set(id,data)
   return data
  }catch{return null}
 }
 function formatSummaryNote(s){
  const lines=['=== TÓM TẮT CẦN NHỚ · '+s.id+' ===',s.overview]
  if(s.points?.length)for(const p of s.points)lines.push('• '+p)
  if(s.commands?.length){lines.push('Lệnh cần nhớ:');for(const c of s.commands)lines.push('  $ '+c)}
  if(s.examTip)lines.push('Mẹo CKA: '+s.examTip)
  return lines.join('\n')
 }
 function saveSummaryToNote(s){
  if(!s||active!==s.id)return false
  const marker='=== TÓM TẮT CẦN NHỚ · '+s.id+' ==='
  const cur=note.value||''
  if(cur.includes(marker)){
   $('.acSave').textContent='✓ Tóm tắt đã có sẵn trong ghi chú bên phải'
   return false
  }
  const block=formatSummaryNote(s)
  note.value=cur.trim()?(cur.trimEnd()+'\n\n'+block):block
  if(put('note.'+active,note.value)){
   $('.acSave').textContent='✓ Đã tự động lưu tóm tắt vào Ghi chú của tôi'
   links()
   return true
  }
  return false
 }
 let sumTimer=null
 function clearSumTimer(){if(sumTimer){clearInterval(sumTimer);sumTimer=null}}
 function closeSummary(){clearSumTimer();if(sumDialog.open)sumDialog.close()}
 function showSummaryPopup(s,opts={}){
  if(!s)return
  clearSumTimer()
  const savedNow=saveSummaryToNote(s)
  const {mode='manual',lab=null,next=null}=opts
  const escHtml=t=>String(t).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;')
  sumDialog.innerHTML=
   '<div class="sumHead"><div><small>Tóm tắt cần nhớ · '+escHtml(s.id)+'</small><h3>'+escHtml(s.title)+'</h3></div><button type="button" class="sumClose" aria-label="Đóng">✕</button></div>'+
   '<div class="sumBody">'+
    '<p class="sumOverview">'+escHtml(s.overview)+'</p>'+
    (s.points?.length?'<div class="sumSec"><h4>Ý trọng tâm cần nhớ</h4><ul class="sumList">'+s.points.map(p=>'<li>'+escHtml(p)+'</li>').join('')+'</ul></div>':'')+
    (s.commands?.length?'<div class="sumSec"><h4>Lệnh / Đường dẫn cần nhớ</h4><div class="sumCmds">'+s.commands.map(c=>'<code>'+escHtml(c)+'</code>').join('')+'</div></div>':'')+
    (s.examTip?'<div class="sumTip"><strong>Mẹo thi CKA:</strong> '+escHtml(s.examTip)+'</div>':'')+
    '<div class="sumSaved">✓ '+(savedNow?'Đã tự động lưu tóm tắt này vào mục "Ghi chú của tôi" bên phải.':'Tóm tắt này đã được lưu trong mục "Ghi chú của tôi" bên phải.')+'</div>'+
   '</div>'+
   '<div class="sumFoot"><span class="sumCount"></span><div class="sumBtns"></div></div>'
  const countEl=sumDialog.querySelector('.sumCount'),btns=sumDialog.querySelector('.sumBtns')
  sumDialog.querySelector('.sumClose').onclick=closeSummary
  sumDialog.oncancel=clearSumTimer
  if(mode==='lab'&&lab){
   let left=3
   countEl.textContent='🧪 Chuẩn bị chuyển sang '+labLabel(lab)+' sau '+left+' giây…'
   const stayBtn=make('button','Dừng để đọc tóm tắt',btns)
   const goBtn=make('button','Làm lab ngay →',btns)
   goBtn.className='sumLabBtn'
   stayBtn.onclick=()=>{clearSumTimer();countEl.textContent='Đã tạm dừng chuyển trang — đọc xong bấm "Làm lab ngay →" nhé.';stayBtn.hidden=true}
   goBtn.onclick=()=>{closeSummary();goToLab(lab)}
   sumTimer=setInterval(()=>{
    left--
    if(left<=0){closeSummary();goToLab(lab)}
    else countEl.textContent='🧪 Chuẩn bị chuyển sang '+labLabel(lab)+' sau '+left+' giây…'
   },1000)
  }else if(mode==='next'&&next){
   let left=5
   if(autoCheck.checked){
    countEl.textContent='Chuyển sang '+next.id+' · '+next.title+' sau '+left+' giây…'
    const stayBtn=make('button','Ở lại đọc tóm tắt',btns)
    const goBtn=make('button','Bài tiếp theo →',btns)
    goBtn.className='sumPrimary'
    stayBtn.onclick=()=>{clearSumTimer();countEl.textContent='Đã dừng tự chuyển — bạn cứ đọc thoải mái nhé.';stayBtn.hidden=true}
    goBtn.onclick=()=>{closeSummary();play(next)}
    sumTimer=setInterval(()=>{
     left--
     if(left<=0){closeSummary();play(next)}
     else countEl.textContent='Chuyển sang '+next.id+' · '+next.title+' sau '+left+' giây…'
    },1000)
   }else{
    countEl.textContent='Đã xong bài '+s.id+'.'
    const closeBtn=make('button','Đóng',btns)
    const goBtn=make('button','Bài tiếp theo →',btns)
    goBtn.className='sumPrimary'
    closeBtn.onclick=closeSummary
    goBtn.onclick=()=>{closeSummary();play(next)}
   }
  }else{
   countEl.textContent='Bạn có thể xem lại bất cứ lúc nào ở mục Ghi chú.'
   const closeBtn=make('button','Đóng',btns)
   closeBtn.className='sumPrimary'
   closeBtn.onclick=closeSummary
  }
  if(!sumDialog.open)sumDialog.showModal()
  sumDialog.querySelector('.sumBody').scrollTop=0
 }
 const get=(key,fallback='')=>{try{return localStorage.getItem('cka.video.'+key)??fallback}catch{return fallback}}
 function put(key,val){
  try{localStorage.setItem('cka.video.'+key,val);return true}
  catch{$('.acSave').textContent='Không lưu được. Kiểm tra bộ nhớ trình duyệt.';return false}
 }
 const clock=t=>[Math.floor(t/60),Math.floor(t%60)].map(x=>String(x).padStart(2,'0')).join(':')
 const secs=s=>s.split(':').reduce((a,b)=>60*a+Number(b),0)
 const make=(tag,label,parent)=>{const el=document.createElement(tag);el.textContent=label;parent.append(el);return el}
 let items=[],active=null,seq=0,lastSave=0,loaded=false,onlyHistory=false
 const historyRows=()=>items.filter(x=>x.vlc).sort((a,b)=>a.vlc.rank-b.vlc.rank)
 function historyMenu(){
  const old=historyRows(),latest=old[0]
  if(!latest)return
  const filter=$('.acHistory')
  filter.hidden=false
  filter.textContent=onlyHistory?'Hiện tất cả video':'Đã mở trong VLC · '+old.length+' bài'
  filter.onclick=()=>{onlyHistory=!onlyHistory;search.value='';historyMenu();list()}
 }
 const done=id=>get('done.'+id)==='1'
 const labDone={k:new Set(),m:new Set()}
 const videoLabs=id=>id?labs.filter(x=>x.stamp.startsWith(id+' ')):[]
 const isLabDone=l=>labDone[l.mode].has(l.n-1)
 const pendingLabs=id=>videoLabs(id).filter(l=>!isLabDone(l))
 const labLabel=l=>(l.mode==='k'?'K3s':'kubeadm')+' · Lab '+l.n+' ('+l.title+')'
 async function refreshLabs(){
  try{
   const [kr,mr]=await Promise.all([
    fetch('/state').catch(()=>null),
    fetch('/nodes-info',{method:'POST',headers:{'Content-Type':'application/json'},body:'{}'}).catch(()=>null)
   ])
   if(kr?.ok){const d=await kr.json();labDone.k=new Set(d.done||[])}
   if(mr?.ok){const d=await mr.json();labDone.m=new Set(d.done||[])}
  }catch{}
  for(const row of items){
   if(get('needLab.'+row.id)==='1'&&!pendingLabs(row.id).length)put('needLab.'+row.id,'0')
  }
 }
 function blockerFor(row){
  if(!row)return null
  const targetIdx=items.findIndex(x=>x.id===row.id)
  if(targetIdx<=0)return null
  for(let i=0;i<targetIdx;i++){
   const v=items[i]
   if(v.id===active||get('needLab.'+v.id)==='1'){
    const todo=pendingLabs(v.id)
    if(todo.length)return {video:v,lab:todo[0]}
   }
  }
  return null
 }
 function updateNextBtn(){
  const idx=items.findIndex(x=>x.id===active)
  const nextBtn=$('.acNext')
  const isLast=idx<0||idx>=items.length-1
  const todo=pendingLabs(active)
  nextBtn.disabled=isLast&&!todo.length
  nextBtn.classList.toggle('locked',todo.length>0)
  nextBtn.textContent=todo.length?'🔒 Làm lab trước':'Bài sau →'
 }
 function progress(){
  const count=items.filter(x=>done(x.id)).length
  $('.acCount').textContent=count+' / '+items.length+' bài hoàn thành'
  $('progress').max=items.length||1;$('progress').value=count
  $('.acDone').textContent=done(active)?'✓ Đã học xong':'Đánh dấu đã học'
  $('.acDone').setAttribute('aria-pressed',done(active))
  updateNextBtn()
  panel.querySelectorAll('[data-vid]').forEach(el=>{
   const id=el.dataset.vid
   const row=items.find(x=>x.id===id)
   const locked=!!blockerFor(row)
   el.firstChild.textContent=locked?'🔒':done(id)?'✓':active===id?'▶':'○'
   el.classList.toggle('finished',done(id))
   el.classList.toggle('locked',locked)
  })
 }
 function list(){
  const container=$('.acChapters'),q=search.value.trim().toLowerCase()
  container.replaceChildren()
  for(const chapter of new Set(items.map(x=>x.chapter))){
   const rows=items.filter(x=>(!onlyHistory||x.vlc)&&x.chapter===chapter&&(chapter+' '+x.id+' '+x.title).toLowerCase().includes(q))
   if(!rows.length)continue
   if(!q&&chapter.startsWith('17.')&&!items.some(x=>x.chapter.startsWith('16.'))){
    const info=make('p','16. Lightning Labs · HTML',container)
    info.style.paddingInline='18px'
   }
   const group=make('details','',container)
   group.open=onlyHistory||!!q||rows.some(x=>x.id===active)
   make('summary',chapter,group)
   for(const row of rows){
    const btn=make('button','',group)
    btn.dataset.vid=row.id
    btn.setAttribute('aria-current',String(active===row.id))
    const vLabs=videoLabs(row.id)
    const labTag=vLabs.length?(pendingLabs(row.id).length?' · [Lab]':' · [✓ Lab]'):''
    make('span','',btn);make('span',row.id.slice(3)+'. '+row.title+labTag+(row.vlc&&onlyHistory&&row.vlc.seconds?' · '+clock(Math.round(row.vlc.seconds)):''),btn)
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
 const player=$('.acPlayer')
 const dubBar=document.createElement('div')
 dubBar.className='acDubOverlay';dubBar.hidden=true
 dubBar.innerHTML=`<div class="acMoreWrap">
  <button type="button" class="acMoreBtn" aria-haspopup="true" aria-expanded="false" title="Cài đặt âm thanh &amp; phụ đề" aria-label="Cài đặt âm thanh và phụ đề">⋮</button>
  <div class="acDubMenu" hidden>
   <div class="acDubTitle">Âm thanh &amp; Phụ đề</div>
   <label><span>Âm thanh</span><select aria-label="Âm thanh"><option value="trucly">Nữ · Trúc Ly (Bắc · Chuẩn AI)</option><option value="thuydung">Nữ · Thùy Dung (Nam · Dịu nhẹ)</option><option value="haidang">Nam · Hải Đăng (Bắc · Tự nhiên)</option><option value="base">Piper · Nhẹ (Cũ)</option><option value="original">Tiếng Anh gốc</option></select></label>
   <label><span>Phụ đề</span><select aria-label="Phụ đề"><option value="en">Tiếng Anh</option><option value="vi">Tiếng Việt</option><option value="both">Song ngữ</option><option value="off">Tắt</option></select></label>
   <label><span>Cỡ chữ</span><select aria-label="Cỡ chữ phụ đề"><option value="xs">Rất nhỏ</option><option value="sm" selected>Nhỏ</option><option value="md">Vừa</option></select></label>
   <small class="acDubStatus" role="status"></small>
  </div>
 </div>`
 player.append(dubBar)
 const moreBtn=dubBar.querySelector('.acMoreBtn'),dubMenu=dubBar.querySelector('.acDubMenu')
 function toggleMenu(open){
  const show=open??dubMenu.hidden
  dubMenu.hidden=!show
  moreBtn.setAttribute('aria-expanded',String(show))
  dubBar.classList.toggle('open',show)
 }
 moreBtn.onclick=e=>{e.stopPropagation();unlock();toggleMenu()}
 dubMenu.onclick=e=>e.stopPropagation()
 document.addEventListener('click',()=>{if(!dubMenu.hidden)toggleMenu(false)})
 document.addEventListener('keydown',e=>{if(e.key==='Escape'&&!dubMenu.hidden)toggleMenu(false)})
 const enable=make('button','Bật tiếng Việt',dubMenu)
 enable.className='acEnableDub'
 let context,original
 function unlock(){
  if(!context){
   context=new AudioContext()
   original=context.createGain()
   context.createMediaElementSource(movie).connect(original).connect(context.destination)
   original.gain.value=usingDub?0:1
  }
  if(context.state==='suspended')context.resume().catch(()=>{})
 }
 button.addEventListener('click',unlock)
 document.addEventListener('click',e=>{
  if(e.target.closest('[data-stamp],#academy'))unlock()
 },true)
 function volume(){
  if(original)original.gain.value=usingDub?0:1
  if(activeVoice){activeVoice.muted=movie.muted;activeVoice.volume=movie.volume}
  enable.hidden=!vi||!trackOK||(usingDub&&!movie.muted&&movie.volume>0&&context?.state==='running')
 }
 enable.onclick=()=>{
  unlock()
  sound.value='trucly';sound.onchange()
  movie.play().catch(()=>{status.textContent='Bấm phát để nghe thuyết minh.'})
 }
 const [sound,captions,subSize]=dubBar.querySelectorAll('select'),status=dubBar.querySelector('.acDubStatus')
 function applySubSize(){
  movie.classList.remove('sub-xs','sub-sm','sub-md')
  movie.classList.add('sub-'+subSize.value)
 }
 subSize.value=['xs','sm','md'].includes(get('subSize','sm'))?get('subSize','sm'):'sm'
 applySubSize()
 subSize.onchange=()=>{put('subSize',subSize.value);applySubSize()}
 let activeVoice=null,vi=null,tracks=[],current=-1,session=0,usingDub=false,trackOK=true
 const warm=new Map()
 const speechUrl=(n,prio)=>'/video/speech/'+active+'/'+n+'/'+sound.value+(prio?'?prio=1':'')
 function disposeAudio(el){
  if(!el)return
  el.onloadedmetadata=el.onplaying=el.onerror=el.onended=null
  el.pause();el.removeAttribute('src');el.load()
 }
 function stopSpeech(){
  disposeAudio(activeVoice);activeVoice=null;current=-1
  if(usingDub)status.textContent=''
 }
 function clearWarm(){
  for(const el of warm.values())disposeAudio(el)
  warm.clear()
 }
 function clearSpeech(){
  session++;stopSpeech();clearWarm()
  if(vi)vi.removeEventListener('cuechange',syncVoice)
  if(original)original.gain.value=1
  usingDub=false;vi=null;tracks=[];toggleMenu(false);dubBar.hidden=true
 }
 function failedVoice(){
  if(!usingDub)return
  stopSpeech();usingDub=false;volume()
  sound.value='original'
  status.textContent='Chưa phát được giọng Việt. Đang dùng tiếng gốc.'
 }
 function prefetchAhead(fromIdx){
  if(!usingDub||!vi?.cues||!active)return
  const cues=vi.cues
  for(const n of warm.keys())if(n<fromIdx||n>fromIdx+8){disposeAudio(warm.get(n));warm.delete(n)}
  for(let n=Math.max(0,fromIdx);n<=fromIdx+8&&n<cues.length;n++){
   if(n===current||warm.has(n))continue
   const el=new Audio();el.preload='auto';el.src=speechUrl(n,false);warm.set(n,el)
  }
 }
 function alignVoice(el,c,nextCue){
  const duration=Math.max(.25,(nextCue?.startTime??c.endTime)-c.startTime)
  const scale=Math.max(.94,Math.min(1.45,el.duration/duration))
  const offset=Math.max(0,movie.currentTime-c.startTime)
  el.playbackRate=Math.max(.6,Math.min(2.25,scale*movie.playbackRate))
  if(offset>.12&&el.duration>0)el.currentTime=Math.min(Math.max(0,el.duration-.05),offset*scale)
 }
 function syncVoice(){
  if(!usingDub||!vi?.cues||movie.paused||movie.seeking||movie.ended||movie.readyState<2)return
  const cues=vi.cues,t=movie.currentTime
  let lo=0,hi=cues.length
  while(lo<hi){const mid=(lo+hi)>>1;if(cues[mid].startTime<=t)lo=mid+1;else hi=mid}
  const i=lo-1,c=cues[i]
  if(i===current&&i>=0)return
  if(!c||c.endTime<=t||c.endTime-t<0.12){
   if(lo<cues.length)prefetchAhead(lo)
   return
  }
  stopSpeech();current=i
  const epoch=session
  const nextCue=cues[i+1]
  let el=warm.get(i)
  if(el){
   warm.delete(i)
  }else{
   el=new Audio()
   el.preload='auto'
   el.src=speechUrl(i,true)
  }
  activeVoice=el
  el.muted=movie.muted
  el.volume=movie.volume
  const startNow=()=>{
   if(activeVoice!==el||current!==i||epoch!==session||!usingDub||movie.paused||movie.seeking)return
   if(Number.isFinite(el.duration)&&el.duration>0)alignVoice(el,c,nextCue)
   el.play().catch(err=>{if(err.name!=='AbortError'&&epoch===session&&current===i&&activeVoice===el)failedVoice()})
  }
  el.onloadedmetadata=startNow
  el.onplaying=()=>{if(current===i)status.textContent=el.muted||!el.volume?'Video đang tắt tiếng. Bấm loa để nghe.':''}
  el.onerror=()=>{if(current===i&&epoch===session&&activeVoice===el)failedVoice()}
  el.onended=()=>{if(current===i&&activeVoice===el)status.textContent=''}
  if(el.readyState>=1)startNow()
  prefetchAhead(i+1)
 }
 function setTracks(){
  for(const el of tracks){
   const show=captions.value===el.srclang||captions.value==='both'
   el.track.mode=show?'showing':'hidden'
  }
 }
 function setVoice(){
  stopSpeech();clearWarm()
  usingDub=sound.value!=='original'&&!!vi&&trackOK
  volume()
  status.textContent=vi&&trackOK?'':'Bài này thiếu phụ đề Việt. Đang dùng tiếng gốc.'
  setTracks();syncVoice()
 }
 function initSpeech(){
  const epoch=session
  tracks=Array.from(movie.querySelectorAll('track'))
  vi=tracks.find(el=>el.srclang==='vi')?.track
  if(vi)vi.addEventListener('cuechange',syncVoice)
  trackOK=true
  dubBar.hidden=false
  for(let idx=0;idx<sound.options.length-1;idx++)sound.options[idx].disabled=!vi
  let savedStyle=get('voiceStyle','trucly')
  if(!['trucly','thuydung','haidang','base','original'].includes(savedStyle))savedStyle='trucly'
  sound.value=vi?savedStyle:'original'
  for(const opt of captions.options)opt.disabled=opt.value==='both'?tracks.length<2:opt.value!=='off'&&!tracks.some(el=>el.srclang===opt.value)
  captions.value=get('subtitle','en')
  if(!captions.selectedOptions.length||captions.selectedOptions[0].disabled)captions.value=tracks[0]?.srclang||'off'
  for(const el of tracks){
   el.onload=()=>{if(epoch===session){syncVoice();if(usingDub&&vi?.cues){const cue=Array.from(vi.cues).findIndex(x=>x.endTime>movie.currentTime);prefetchAhead(Math.max(0,cue))}}}
   el.onerror=()=>{if(epoch===session&&el.srclang==='vi'){trackOK=false;sound.value='original';setVoice()}}
  }
  setVoice()
 }
 sound.onchange=()=>{put('voiceStyle',sound.value);setVoice()}
 captions.onchange=()=>{put('subtitle',captions.value);setTracks()}
 for(const event of ['timeupdate','playing','seeked'])movie.addEventListener(event,syncVoice)
 for(const event of ['pause','waiting','seeking','ended'])movie.addEventListener(event,stopSpeech)
 movie.addEventListener('ratechange',()=>{if(!movie.paused){stopSpeech();syncVoice()}})
 movie.addEventListener('volumechange',()=>{
  volume()
  if(usingDub)status.textContent=movie.muted||movie.volume===0?'Video đang tắt tiếng. Bấm loa để nghe.':''
 })
 movie.addEventListener('playing',volume)
 let autoTimer=null,autoLeft=0,autoTarget=null,autoLab=null
 const autoBar=$('.acAutoNext'),autoMsg=autoBar.querySelector('span'),autoGo=$('.acAutoGo'),autoStop=$('.acAutoStop'),autoCheck=$('.acAutoToggle input')
 autoCheck.checked=get('autoNext','1')!=='0'
 autoCheck.onchange=()=>{put('autoNext',autoCheck.checked?'1':'0');if(!autoCheck.checked&&!autoLab)cancelAutoNext()}
 function cancelAutoNext(){
  if(autoTimer){clearInterval(autoTimer);autoTimer=null}
  autoTarget=null;autoLab=null;autoBar.hidden=true;autoBar.classList.remove('labGate')
 }
 function goToLab(lab){
  cancelAutoNext()
  hide()
  teacher.go(lab.mode+lab.n)
 }
 function showLabBlocked(block){
  cancelAutoNext()
  autoLab=block.lab
  autoBar.classList.add('labGate')
  autoMsg.textContent='🔒 Bạn cần hoàn thành '+labLabel(block.lab)+' (của bài '+block.video.id+') trước khi học video tiếp theo.'
  autoGo.textContent='Làm lab ngay →'
  autoStop.textContent='Đóng'
  autoBar.hidden=false
 }
 function startLabRedirect(lab){
  cancelAutoNext()
  autoLab=lab;autoLeft=3
  autoBar.classList.add('labGate')
  autoGo.textContent='Làm lab ngay →'
  autoStop.textContent='Ở lại xem lại'
  autoMsg.textContent='🧪 Bài này có lab bắt buộc: '+labLabel(lab)+' — Chuẩn bị chuyển sang làm lab sau '+autoLeft+' giây…'
  autoBar.hidden=false
  autoTimer=setInterval(()=>{
   autoLeft--
   if(autoLeft<=0){const l=autoLab;if(l)goToLab(l)}
   else autoMsg.textContent='🧪 Bài này có lab bắt buộc: '+labLabel(lab)+' — Chuẩn bị chuyển sang làm lab sau '+autoLeft+' giây…'
  },1000)
 }
 autoStop.onclick=cancelAutoNext
 autoGo.onclick=()=>{
  if(autoLab){goToLab(autoLab);return}
  const next=autoTarget;cancelAutoNext();if(next)play(next)
 }
 function startAutoNext(){
  cancelAutoNext()
  if(!autoCheck.checked||online)return
  const idx=items.findIndex(x=>x.id===active)
  const next=idx>=0?items[idx+1]:null
  if(!next)return
  autoTarget=next;autoLeft=5
  autoGo.textContent='Chuyển ngay →'
  autoStop.textContent='Hủy'
  autoMsg.textContent='Chuyển sang '+next.id+' · '+next.title+' sau '+autoLeft+' giây…'
  autoBar.hidden=false
  if(usingDub&&next.subs?.includes('vi'))fetch('/video/speech/'+next.id+'/0/'+sound.value).catch(()=>{})
  autoTimer=setInterval(()=>{
   autoLeft--
   if(autoLeft<=0){const t=autoTarget;cancelAutoNext();if(t)play(t)}
   else autoMsg.textContent='Chuyển sang '+next.id+' · '+next.title+' sau '+autoLeft+' giây…'
  },1000)
 }
 movie.addEventListener('play',cancelAutoNext)
 movie.addEventListener('seeking',cancelAutoNext)
 // --- Google Drive Synced Vietnamese Dubbing Player ---
 const driveDubBox=$('.acDriveDub'),driveCapBox=$('.acDriveCap')
 const dPlay=$('.acDrivePlay'),dBack=$('.acDriveBack'),dFwd=$('.acDriveFwd'),dSeek=$('.acDriveSeek'),dTime=$('.acDriveTime')
 const dVoice=$('.acDriveVoice'),dRate=$('.acDriveRate'),dCapMode=$('.acDriveCapMode'),dStat=$('.acDriveStat')
 const dCapEn=driveCapBox.querySelector('.capEn'),dCapVi=driveCapBox.querySelector('.capVi')
 const dAudio=new Audio(),dWarm=new Map()
 let dData=null,dPlaying=false,dPos=0,dLastTick=0,dRaf=0,dCur=-1,dEpoch=0
 dVoice.value=['trucly','thuydung','haidang','base'].includes(get('voiceStyle','trucly'))?get('voiceStyle','trucly'):'trucly'
 dRate.value=get('rate','1')
 dCapMode.value=['en','vi','both','off'].includes(get('subtitle','en'))?get('subtitle','en'):'en'
 function dStopAudio(){dAudio.pause();dCur=-1}
 function dClear(){
  dEpoch++;dPlaying=false;dStopAudio()
  if(dRaf){cancelAnimationFrame(dRaf);dRaf=0}
  dAudio.removeAttribute('src');dAudio.load()
  for(const el of dWarm.values()){el.removeAttribute('src');el.load()}
  dWarm.clear();dData=null;dPos=0
  dPlay.setAttribute('aria-pressed','false');dPlay.textContent='▶ Phát thuyết minh'
  dStat.textContent='';dCapEn.textContent='';dCapVi.textContent=''
  driveDubBox.hidden=true;driveCapBox.hidden=true
 }
 function dFindCue(arr,t){
  if(!arr?.length)return -1
  let lo=0,hi=arr.length
  while(lo<hi){const mid=(lo+hi)>>1;if(arr[mid].s<=t)lo=mid+1;else hi=mid}
  const i=lo-1
  return i>=0&&arr[i].e>t?i:-1
 }
 function dNextCue(arr,t){
  if(!arr?.length)return -1
  let lo=0,hi=arr.length
  while(lo<hi){const mid=(lo+hi)>>1;if(arr[mid].e<=t)lo=mid+1;else hi=mid}
  return lo<arr.length?lo:-1
 }
 function dRenderUI(){
  const dur=dData?.duration||0
  dSeek.max=Math.max(1,dur);dSeek.value=Math.min(dur,dPos)
  dTime.textContent=clock(dPos)+' / '+clock(dur)
  const cm=dCapMode.value
  driveCapBox.hidden=!online||!dData||cm==='off'
  if(!driveCapBox.hidden){
   const ei=dFindCue(dData.en,dPos),viIdx=dFindCue(dData.vi,dPos)
   dCapEn.hidden=cm==='vi';dCapVi.hidden=cm==='en'
   dCapEn.textContent=ei>=0?dData.en[ei].t:''
   dCapVi.textContent=viIdx>=0?dData.vi[viIdx].t:''
  }
 }
 function dPlayCue(i){
  if(!dPlaying||!dData?.vi?.length||i<0||i===dCur)return
  const c=dData.vi[i]
  if(!c||c.e-dPos<0.15)return
  dStopAudio();dCur=i
  const ep=dEpoch,vid=active,vStyle=dVoice.value,rate=Number(dRate.value)||1
  const url=(k,prio)=>'/video/speech/'+vid+'/'+(dData.vi[k].n??k)+'/'+vStyle+(prio?'?prio=1':'')
  dStat.textContent='Đang tạo giọng…'
  dAudio.onloadedmetadata=()=>{
   if(ep!==dEpoch||dCur!==i||!dPlaying)return
   const dur=Math.max(.25,(dData.vi[i+1]?.s??c.e)-c.s)
   const scale=Math.max(.94,Math.min(1.42,dAudio.duration/dur))
   const offset=Math.max(0,dPos-c.s)
   dAudio.playbackRate=Math.max(.6,Math.min(2.25,scale*rate))
   if(offset>.4)dAudio.currentTime=Math.min(dAudio.duration,offset*scale)
  }
  dAudio.onplaying=()=>{if(ep===dEpoch&&dCur===i)dStat.textContent='Đang đọc tiếng Việt'}
  dAudio.onerror=()=>{if(ep===dEpoch&&dCur===i)dStat.textContent='Chưa phát được câu này'}
  dAudio.onended=()=>{if(ep===dEpoch&&dCur===i)dStat.textContent=''}
  dAudio.src=url(i,true)
  dAudio.play().catch(()=>{})
  for(const k of dWarm.keys())if(k<=i||k>i+5)dWarm.delete(k)
  for(let k=i+1;k<=i+5&&k<dData.vi.length;k++)if(!dWarm.has(k)){
   const el=new Audio();el.preload='auto';el.src=url(k,false);dWarm.set(k,el)
  }
 }
 function dStep(now){
  if(!dPlaying)return
  const dt=Math.min(.25,(now-dLastTick)/1000)*(Number(dRate.value)||1)
  dLastTick=now;dPos+=dt
  if(dData&&dPos>=dData.duration){
   dPos=dData.duration;dPlaying=false;dStopAudio()
   dPlay.setAttribute('aria-pressed','false');dPlay.textContent='▶ Phát thuyết minh'
   dStat.textContent='Đã hết bài thuyết minh'
   dRenderUI();return
  }
  dRenderUI()
  const idx=dFindCue(dData?.vi,dPos)
  if(idx>=0&&idx!==dCur)dPlayCue(idx)
  dRaf=requestAnimationFrame(dStep)
 }
 async function dTogglePlay(){
  if(!dData?.vi?.length)return
  if(dPlaying){
   dPlaying=false;dStopAudio()
   if(dRaf){cancelAnimationFrame(dRaf);dRaf=0}
   dPlay.setAttribute('aria-pressed','false');dPlay.textContent='▶ Phát thuyết minh'
   dStat.textContent='Đã tạm dừng';return
  }
  const ep=dEpoch
  dPlaying=true;dPlay.setAttribute('aria-pressed','true');dPlay.textContent='⏸ Tạm dừng'
  dStat.textContent='Đang chuẩn bị giọng đọc…'
  const nextIdx=dNextCue(dData.vi,dPos)
  if(nextIdx>=0){
   try{
    const n=dData.vi[nextIdx].n??nextIdx
    const r=await fetch('/video/speech/'+active+'/'+n+'/'+dVoice.value+'?prio=1',{signal:AbortSignal.timeout(60000)})
    if(r.ok)await r.arrayBuffer()
   }catch{}
  }
  if(ep!==dEpoch||!dPlaying)return
  dLastTick=performance.now()
  const curIdx=dFindCue(dData.vi,dPos)
  if(curIdx>=0)dPlayCue(curIdx)
  else dStat.textContent='Đang chạy đồng bộ…'
  dRaf=requestAnimationFrame(dStep)
 }
 function dJump(sec){
  if(!dData)return
  dPos=Math.max(0,Math.min(dData.duration,sec))
  dStopAudio();dRenderUI()
  if(dPlaying){dLastTick=performance.now();const idx=dFindCue(dData.vi,dPos);if(idx>=0)dPlayCue(idx)}
 }
 dPlay.onclick=dTogglePlay
 dBack.onclick=()=>dJump(dPos-5)
 dFwd.onclick=()=>dJump(dPos+5)
 dSeek.oninput=()=>dJump(Number(dSeek.value))
 dVoice.onchange=()=>{put('voiceStyle',dVoice.value);dWarm.clear();dStopAudio();if(dPlaying){const idx=dFindCue(dData?.vi,dPos);if(idx>=0)dPlayCue(idx)}}
 dRate.onchange=()=>{put('rate',dRate.value);if(dPlaying&&dCur>=0){dStopAudio();dPlayCue(dFindCue(dData?.vi,dPos))}}
 dCapMode.onchange=()=>{put('subtitle',dCapMode.value);dRenderUI()}
 async function initDriveDub(id,at){
  const ep=dEpoch
  dPos=at||0;dData=null
  driveDubBox.hidden=false;dStat.textContent='Đang tải phụ đề thuyết minh…'
  try{
   const r=await fetch('/video/cues/'+id)
   if(ep!==dEpoch||active!==id)return
   if(!r.ok){driveDubBox.hidden=true;return}
   dData=await r.json()
   if(ep!==dEpoch||active!==id)return
   dStat.textContent=dData.vi?.length?'Sẵn sàng · Bấm Phát cùng video Drive':'Bài này chưa có phụ đề Việt'
   dPlay.disabled=!dData.vi?.length
   dRenderUI()
  }catch{if(ep===dEpoch)driveDubBox.hidden=true}
 }
 function reset(){
  dClear()
  closeSummary()
  cancelAutoNext()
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
  for(const lab of videoLabs(active)){
   const row=make('div','',box),time=lab.stamp.slice(6),cleared=isLabDone(lab)
   const head=make('small',(lab.mode==='k'?'K3s':'kubeadm')+' · Lab '+lab.n,row)
   const badge=make('span',cleared?'✓ Đã đạt':'Bắt buộc · Chưa làm',head)
   badge.className='acLabBadge '+(cleared?'done':'todo')
   make('b',lab.title,row)
   if(online)make('small','Mốc '+time+' · ',row)
   else make('button','▷ '+time,row).onclick=()=>{movie.currentTime=secs(time);movie.play().catch(()=>{})}
   make('button',cleared?'Xem lại lab →':'Làm lab ngay →',row).onclick=()=>goToLab(lab)
  }
  if(!box.childElementCount)make('p','Bài này chưa có lab gắn trực tiếp.',box)
 }
 function play(row,at,force=false){
  if(!row)return
  if(!force){
   const block=blockerFor(row)
   if(block){showLabBlocked(block);return}
  }
  reset();active=row.id;put('last',active);search.value=''
  $('.acError').textContent=''
  $('.acChapter').textContent=row.chapter
  $('h2').textContent=row.id+' · '+row.title
  $('.acPrev').disabled=row===items[0];updateNextBtn()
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
   initDriveDub(row.id,at)
   return
  }
  const position=at??Number(get(active,row.vlc?.seconds||0))
  movie.onloadedmetadata=async()=>{
   if(active!==row.id)return
   if(position>0&&position<movie.duration)movie.currentTime=position
   loaded=true
   movie.playbackRate=Number(get('rate','1'))
   const epoch=session
   if(usingDub&&vi?.cues){
    const cue=Math.max(0,Array.from(vi.cues).findIndex(x=>x.endTime>movie.currentTime))
    const first=new Audio();first.preload='auto';first.src=speechUrl(cue,true);warm.set(cue,first)
    prefetchAhead(cue+1)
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
    $('.acStamp').hidden=cloud;$('.acActions select').hidden=cloud;$('.acAutoToggle').hidden=cloud
    onlyHistory=false
    $('.acHistory').hidden=true
    if(!cloud)historyMenu()
    await refreshLabs()
    const id=target?.slice(0,5)||get('last')||article.querySelector('[data-stamp]')?.dataset.stamp.slice(0,5)
    play(items.find(x=>x.id===id)||items[0],target?secs(target.slice(6)):undefined,true)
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
 movie.onended=async()=>{
  if(!loaded)return
  const cur=active
  put('done.'+cur,1);save()
  const [summaryData]=await Promise.all([fetchSummary(cur),refreshLabs()])
  if(active!==cur)return
  const todo=pendingLabs(cur)
  if(todo.length){
   put('needLab.'+cur,'1')
   progress();related()
   if(summaryData)showSummaryPopup(summaryData,{mode:'lab',lab:todo[0]})
   else startLabRedirect(todo[0])
  }else{
   put('needLab.'+cur,'0')
   progress();related()
   const idx=items.findIndex(x=>x.id===cur)
   const next=idx>=0?items[idx+1]:null
   if(next&&usingDub&&next.subs?.includes('vi'))fetch('/video/speech/'+next.id+'/0/'+sound.value).catch(()=>{})
   if(summaryData)showSummaryPopup(summaryData,{mode:'next',next})
   else startAutoNext()
  }
 }
 $('.acActions select').onchange=()=>{movie.playbackRate=parseFloat($('.acActions select').value)}
 movie.onratechange=()=>{
  if(!loaded)return
  put('rate',movie.playbackRate)
  $('.acActions select').value=movie.playbackRate+'×'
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
 $('.acNext').onclick=()=>{
  const todo=pendingLabs(active)
  if(todo.length){
   const curRow=items.find(x=>x.id===active)||{id:active}
   showLabBlocked({video:curRow,lab:todo[0]})
   return
  }
  play(items[items.findIndex(x=>x.id===active)+1])
 }
 $('.acPrev').onclick=()=>play(items[items.findIndex(x=>x.id===active)-1])
 const wideBtn=$('.acWide')
 $('.acSumBtn').onclick=async()=>{
  if(!active)return
  const s=await fetchSummary(active)
  if(s)showSummaryPopup(s,{mode:'manual'})
  else $('.acError').textContent='Chưa có tóm tắt cho bài này (hãy mở chế độ Trên máy).'
 }
 function syncWide(){
  const on=panel.classList.contains('theater')
  wideBtn.setAttribute('aria-pressed',String(on))
  wideBtn.textContent=on?'Thu gọn':'Mở rộng'
 }
 wideBtn.onclick=()=>{
  panel.classList.toggle('theater')
  if(panel.classList.contains('theater'))panel.classList.remove('hideList')
  syncWide()
 }
 $('.acBack').onclick=hide
 button.onclick=()=>panel.hidden?open():hide()
 document.addEventListener('click',event=>{
  const trigger=event.target.closest('[data-stamp]')
  if(trigger&&!button.hidden){trigger.closest('dialog')?.close();open(trigger.dataset.stamp)}
  if(!panel.hidden&&event.target.closest('#menu')){
   event.preventDefault();event.stopImmediatePropagation()
   if(panel.classList.contains('theater')){panel.classList.remove('theater');syncWide()}
   else panel.classList.toggle('hideList')
   return
  }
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
