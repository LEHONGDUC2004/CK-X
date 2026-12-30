const $=s=>document.querySelector(s),el=id=>document.getElementById(id)
const icons=()=>lucide.createIcons(),ic=n=>'<i data-lucide="'+n+'"></i>'
const esc=s=>String(s).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;')
const button=(id,label,cl='',more='')=>'<button data-action="'+id+'" class="'+cl+'" '+more+'>'+label+'</button>'
const num=i=>String(i+1).padStart(2,'0'), modal=$('dialog')
let state,active,waiting=false,terminals={},toastid
function toast(msg){el('toast').textContent=msg;el('toast').hidden=false;clearTimeout(toastid);toastid=setTimeout(()=>el('toast').hidden=true,4000)}
async function call(id,data={}){
 const r=await fetch('/'+id,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)})
 const a=await r.json()
 if(!r.ok)throw Error(a.error||'Mở lại Mo CKA Lab.cmd')
 state=a
}
function start(){
 el('welcome').hidden=false
 const opening=state.phase==='waiting'
 el('startbox').innerHTML=(opening?'<div class="loader"></div>':'')+'<strong>CKA &nbsp; / &nbsp; KUBEADM</strong><h1>'+(opening?'Đang chuẩn bị cụm':'Dựng cụm từ đầu')+'</h1><div class="cluster">'+state.names.map((n,i)=>'<div>'+ic(i?'server':'network')+'<b>'+n+'</b><small>'+(i?'Worker '+i:'Control plane')+'</small></div>').join('')+'</div><p>'+esc(state.status||'13 lab nối tiếp nhau, từ cài kubelet đến bảo trì worker và kiểm tra kết nối giữa các Pod.')+'</p>'+(opening?'<small>Có thể mất vài phút. Bạn có thể đóng tab rồi mở lại sau.</small>':'<p>Ba node là container đặc quyền riêng trong Docker Desktop. Chỉ chạy lệnh bạn hiểu. Terminal dùng quyền root trong node lab. Không dán mã hoặc thông tin bí mật từ hệ thống khác.</p>'+button('resume',state.done.length?'Tiếp tục học':'Mở cụm thực hành','primary')+' <a href="/">Về lộ trình</a>')
 icons()
}
function showDialog(title,body){
 el('modal').innerHTML='<div class="pair"><h2>'+title+'</h2>'+button('close',ic('x'))+'</div>'+body
 icons();modal.showModal()
}
function conn(){
 const live=terminals[active]?.ws.readyState===1
 el('conn').className=live?'live':''
 el('conn').innerHTML=live?'Đã kết nối':button('reconnect','Kết nối lại')
}
function resize(x){
 if(!x.box.offsetWidth||!x.box.offsetHeight)return
 x.fit.fit()
 if(x.ws.readyState===1)x.ws.send(JSON.stringify({cols:x.term.cols,rows:x.term.rows}))
}
function connect(node){
 const old=terminals[node]
 if(old){old.ws.onclose=null;old.ws.close();old.ro.disconnect();old.term.dispose();old.box.remove()}
 const box=document.createElement('div');box.className='screen';el('shells').appendChild(box)
 const term=new Terminal({fontSize:innerWidth<=760?13:15,fontFamily:'Consolas,monospace',lineHeight:1.24,cursorBlink:true,cursorStyle:'bar',scrollback:4000,theme:{background:'#101827',foreground:'#e1eaff',cursor:'#82e4d2',blue:'#81a9ff',brightBlue:'#97baff',green:'#76ddbc',cyan:'#73cefe',brightCyan:'#7cdeed'}})
 const fit=new FitAddon.FitAddon();term.loadAddon(fit);term.open(box)
 const ws=new WebSocket('ws://'+location.host+'/kadm/'+node);ws.binaryType='arraybuffer'
 const x=terminals[node]={term,box,fit,ws}
 x.ro=new ResizeObserver(()=>requestAnimationFrame(()=>{if(terminals[node]===x)resize(x)}));x.ro.observe(box)
 stepTicks.attach(term,node)
 const sendData=data=>{if(ws.readyState===1)ws.send(JSON.stringify({data}))}
 term.onData(window.engTerm?window.engTerm.createFilter(sendData):sendData)
 window.engTerm?.mountToggle(document.querySelector('.bartop'))
 term.attachCustomKeyEventHandler(e=>{
  if(e.ctrlKey&&e.key.toLowerCase()==='c'&&term.hasSelection()){
   if(e.type==='keydown')navigator.clipboard.writeText(term.getSelection().replace(/\\\r?\n\s*/g,' '))
   return false
  }
  return true
 })
 ws.onopen=()=>{resize(x);if(active===node)conn()}
 ws.onmessage=e=>term.write(new Uint8Array(e.data))
 ws.onclose=()=>{if(active===node)conn()}
}
function showShell(on){document.body.classList.toggle('terminal',on);document.body.classList.remove('drawer');requestAnimationFrame(()=>{if(active){resize(terminals[active]);if(on)terminals[active].term.focus()}})}
function select(node,focus=false){
 if(!terminals[node])connect(node)
 active=node
 for(const [key,x] of Object.entries(terminals))x.box.classList.toggle('on',key===node)
 document.querySelectorAll('#machines button').forEach(b=>b.classList.toggle('on',b.dataset.node===node))
 el('terminalname').textContent=node;el('ip').textContent='172.29.244.'+(10+state.names.indexOf(node))
 conn()
 if(focus){showShell(innerWidth<=760);terminals[node].term.focus()}
 requestAnimationFrame(()=>resize(terminals[node]))
}
function sidebar(){
 const i=state.index
 el('progress').innerHTML='<div class="pair"><b>Quản trị cụm</b><small>'+state.done.length+' / '+state.course.length+' bài</small></div><div class="bar"><div style="width:'+state.done.length/state.course.length*100+'%"></div></div>'
 let group='',content=''
 state.course.forEach((l,j)=>{
  if(l.group!==group){group=l.group;content+='<h4>'+esc(group)+'</h4>'}
  const done=state.done.includes(j)
  content+=button('lesson','<span class="num '+(done?'done':'')+'">'+(done?ic('check'):num(j))+'</span>'+esc(l.title),i===j?'selected':'','data-i="'+j+'"')
 })
 el('list').innerHTML=content
 requestAnimationFrame(()=>$('#list .selected')?.scrollIntoView({block:'nearest'}))
}
function score(fresh=false){
 const i=state.index,checks=(fresh||state.done.includes(i))?state.passed[i]:null,l=state.course[i]
 el('grade').innerHTML='<div class="result"><b>'+(checks?(checks.every(Boolean)?'✓ Đã hoàn thành · ':'Đạt ')+checks.filter(Boolean).length+'/'+l.criteria.length+' tiêu chí':'Tiêu chí chấm')+'</b>'+l.criteria.map((name,j)=>'<p class="'+(checks?(checks[j]?'pass':'miss'):'')+'">'+ic(checks?(checks[j]?'circle-check':'circle-x'):'circle')+esc(name)+'</p>').join('')+(checks&&!checks.every(Boolean)?'<p>Kiểm tra lại các dòng chưa đạt. Nếu vừa chạy lệnh, chờ trạng thái ổn định rồi chấm lại.</p>':'')+'</div>'
 sidebar();icons()
}
function draw(){
 const i=state.index,l=state.course[i]
 el('welcome').hidden=true
 el('machines').innerHTML=state.names.map((n,j)=>button('machine',ic(j?'server':'network')+n+'<small>'+(j?'Worker '+j:'Control plane')+'</small>','','data-node="'+n+'"')).join('')
 $('article').innerHTML='<div class="eyebrow">Kubeadm &nbsp; / &nbsp; LAB '+num(i)+' / '+state.course.length+'</div><h1>'+esc(l.title)+'</h1><p class="goal">'+esc(l.goal)+'</p>'+teacher.topic('m',i)+l.steps.map((s,j)=>{
  const target='data-node="'+s.node+'" data-i="'+j+'"'
  return '<div class="step"><div class="row"><span class="num">'+(j+1)+'</span>'+esc(s.title)+'</div><div class="cmd nodeTarget"><div class="cmdrow">'+ic('terminal')+s.node+'<div class="right">'+button('machine','Mở terminal','',target)+'</div></div></div>'+teacher.hint('m',i,j,(s.code?'<div class="cmd"><pre>'+esc(s.code)+'</pre></div>':'')+'<p>'+esc(s.tip)+'</p>')+'</div>'
 }).join('')+'<div id="grade"></div>'
 $('article').scrollTop=0
 $('footer').innerHTML=button('prev',ic('chevron-left'),'outline',i?'':'disabled')+button('check',ic('list-checks')+'Chấm bài','primary')+button('next',i===state.course.length-1?'Tổng kết':'Bài tiếp '+ic('chevron-right'),'outline')
 stepTicks.paint();score();select(l.steps[0].node)
}
async function refresh(){
 try{
  if(location.hash.length>1){
   const key=teacher.key
   window.history.replaceState(null,'','/kubeadm')
   if(key)await call('login',{key})
  }
  await call('nodes-info')
  if(state.phase==='ready'){draw();await teacher.start()}
  else{start();if(state.phase==='waiting')setTimeout(refresh,2500)}
 }catch(e){el('welcome').hidden=false;el('startbox').innerHTML='<h2>KubeLab</h2><p>'+esc(e.message)+'</p><a href="/">Về lộ trình</a>'}
}
async function handle(b){
 const act=b.dataset.action,i=Number(b.dataset.i),n=b.dataset.node
 if(act==='close')return modal.close()
 if(['resume','pause','rebuild'].includes(act)){
  modal.close()
  await call(act,{confirm:act==='rebuild'?'REBUILD':''})
  if(act==='rebuild')stepTicks.clear()
  Object.values(terminals).forEach(x=>{x.ws.close();x.ro.disconnect();x.term.dispose();x.box.remove()})
  terminals={};active=null
  start();return setTimeout(refresh,1500)
 }
 if(act==='machine')return select(n,true)
 if(act==='reconnect'){connect(active);return select(active,true)}
 if(act==='check'){
  b.textContent='Đang chấm…';b.disabled=true
  try{await call('nodes-check',{i:state.index});if(state.done.includes(state.index)&&!$('article .completeMark'))$('article .intro').insertAdjacentHTML('beforebegin','<div class="completeMark earned">✓ Đã hoàn thành bài lab</div>');score(true);$('article').scrollTop=$('article').scrollHeight}
  finally{b.innerHTML=ic('list-checks')+'Chấm bài';b.disabled=false;icons()}
  return
 }
 const idx=act==='lesson'?i:state.index+(act==='prev'?-1:1)
 if(idx===state.course.length)return showDialog('Kết quả thực hành','<p>Đã hoàn thành <b>'+state.done.length+' / '+state.course.length+'</b> bài. Tiến độ đã lưu theo từng mốc kiểm tra. Các bước bảo trì sau có thể thay đổi trạng thái của bước trước.</p>'+button('close','Quay lại','primary'))
 await call('nodes-go',{i:idx});showShell(false);draw()
}
document.addEventListener('click',async e=>{
 const b=e.target.closest('button[data-action]');if(!b||waiting)return
 try{waiting=true;await handle(b)}catch(e){toast(e.message)}finally{waiting=false}
})
el('plan').onclick=()=>teacher.open()
el('menu').onclick=()=>document.body.classList.toggle(innerWidth<=1000?'drawer':'collapsed')
el('reset').onclick=()=>showDialog('Làm lại từ đầu?','<p>Xóa ba node kadm-cp, kadm-w1, kadm-w2 cùng dữ liệu và tiến độ của 13 bài kubeadm. Các bài K3s cũ và lịch sử thi thử được giữ nguyên.</p>'+button('rebuild','Xóa và dựng lại','outline warn')+button('close','Hủy'))
el('pause').onclick=()=>showDialog('Tạm dừng cụm?','<p>Dừng cả ba máy để giải phóng RAM. Dữ liệu và tiến độ được giữ lại. Mọi lệnh đang chạy sẽ dừng.</p>'+button('pause','Tạm dừng','primary')+button('close','Hủy'))
el('help').onclick=()=>showDialog('Học trên ba node','<p>Bấm tab tên máy hoặc Mở terminal để đổi node rồi tự gõ lệnh. Chỉ lệnh kubeadm join được dán ở bài 05 trên worker. Chờ dấu # xuất hiện trước khi chạy lệnh kế tiếp. Để sao chép, bôi đen văn bản rồi nhấn Ctrl+C. Khi không bôi đen, Ctrl+C sẽ ngắt lệnh.</p><p>Chờ dấu hoàn thành bài trước khi sang bài sau. Hệ thống lưu các mốc đã đạt, kể cả khi bài sau thay đổi trạng thái cụm. Nếu node chưa Ready, thử <code>journalctl -u kubelet -n 20</code> và <code>crictl ps -a</code> tại node đó.</p><p>Terminal dùng quyền root trong node Docker đặc quyền. Chỉ dùng trên máy cá nhân. Khi đóng tab, các node vẫn hoạt động. Dùng Tạm dừng cụm để ngừng chúng.</p><a href="https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/create-cluster-kubeadm/" target="_blank" rel="noreferrer">Tài liệu Kubernetes</a>')
el('clear').onclick=()=>terminals[active].term.clear()
el('expand').onclick=()=>document.body.classList.toggle('wide')
el('down').onclick=()=>{const x=terminals[active];x.term.options.fontSize=Math.max(11,x.term.options.fontSize-1);resize(x)}
el('up').onclick=()=>{const x=terminals[active];x.term.options.fontSize=Math.min(24,x.term.options.fontSize+1);resize(x)}
el('showLesson').onclick=()=>showShell(false);el('showShell').onclick=()=>showShell(true)
document.addEventListener('keydown',e=>{if(e.key==='Escape')document.body.classList.remove('wide','drawer')})
icons();refresh()
