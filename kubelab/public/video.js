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
 function reset(){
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
  movie.onloadedmetadata=()=>{
   if(active!==row.id)return
   if(position>0&&position<movie.duration)movie.currentTime=position
   loaded=true
   movie.playbackRate=Number(get('rate','1'))
   movie.play().catch(()=>{})
  }
  movie.src='/video/'+active
  for(const lang of row.subs){
   const track=document.createElement('track')
   track.kind='subtitles';track.srclang=lang;track.label=lang==='vi'?'Tiếng Việt':'English'
   track.default=lang==='vi';track.src='/video/'+active+'/'+lang;movie.append(track)
  }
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
