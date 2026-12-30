const $=id=>document.getElementById(id),paper=document.querySelector('article'),footer=document.querySelector('footer')
const esc=s=>s.replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;'),num=i=>String(i).padStart(3,'0')
let node='',until=0,bank=[],done=[],active=0,choice=1,busy=false,ws,timer,tip
const term=new Terminal({fontFamily:'Consolas, monospace',fontSize:15,lineHeight:1.22,cursorBlink:true,theme:{background:'#101827',foreground:'#f0f6ff'}})
const fit=new FitAddon.FitAddon();term.loadAddon(fit);term.open($('shell'))
function toast(t){$('toast').textContent=t;$('toast').hidden=false;clearTimeout(tip);tip=setTimeout(()=>$('toast').hidden=true,2700)}
function report(t,ok=false){$('report').textContent=t;$('report').className=ok?'ok':''}
function resize(){
 if(!$('shell').offsetWidth)return
 fit.fit()
 if(ws?.readyState===1)ws.send(JSON.stringify({cols:term.cols,rows:term.rows}))
}
new ResizeObserver(resize).observe($('shell'))
async function call(path,d={}){
 const r=await fetch('/'+path,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({...d,node})})
 const v=await r.json()
 if(!r.ok)throw Error(v.error||'Hãy mở lại KubeLab.')
 return v
}
function connect(){
 if(!active)return
 ws?.close();term.reset()
 const sock=ws=new WebSocket('ws://'+location.host+'/shell/cka-rescue/'+node)
 sock.binaryType='arraybuffer'
 sock.onmessage=e=>{if(ws===sock)term.write(new Uint8Array(e.data))}
 sock.onopen=()=>{resize();$('conn').textContent='Đã kết nối';term.focus()}
 sock.onclose=()=>{if(ws===sock)$('conn').textContent='Đã ngắt'}
}
$('shell').addEventListener('paste',e=>{e.preventDefault();e.stopImmediatePropagation();toast('Bạn hãy tự gõ lệnh để luyện nhớ.')},true)
const sendTerm=data=>{
 if(ws?.readyState!==1||busy||choice!==active)return
 ws.send(JSON.stringify({data}))
 if(data.includes('\r')){until=Date.now()+95000;schedule()}
}
term.onData(window.engTerm?window.engTerm.createFilter(sendTerm):sendTerm)
window.engTerm?.mountToggle(document.querySelector('.bartop'))
function schedule(ms=1200){
 clearTimeout(timer)
 const id=active
 timer=setTimeout(()=>{if(id&&active===id&&!busy)verify(true)},ms)
}
async function verify(auto=false){
 const id=active
 if(!id||busy||choice!==id)return
 try{
  const v=await call('drill-verify',{id})
  if(active!==id||busy)return
  done=v.done
  if(choice!==id)return
  v.checks.forEach((ok,i)=>{
    const el=$('step'+i)
    el.classList.toggle('good',ok)
    el.querySelector('span').textContent=ok?'✓':String(i+1)+'.'
  })
  const score=v.checks.filter(Boolean).length
  report(score+' / '+v.checks.length+' bước · '+Math.round(100*score/v.checks.length)+'%'+(v.result?' · Đã lưu kết quả':''),v.result)
  if(!v.result&&Date.now()<until)schedule(4800)
  if(v.result){list();if(choice===id){$('passed').textContent='✓ Đã từng đạt';if(!auto)toast('✓ Đã từng đạt')}}
 }catch(e){if(!auto)toast(e.message)}
}
function visible(){
 const query=$('find').value.toLowerCase().trim(),mode=$('filter').value
 return bank.filter(b=>(!$('topics').value||b.topic===$('topics').value)&&(!mode||(mode==='fix'?b.fix:mode==='done'?done.includes(b.id):!done.includes(b.id)))&&(num(b.id)+' '+b.title+' '+b.q).toLowerCase().includes(query))
}
function list(){
 $('stats').textContent=done.length+' / 12 bài đạt'
 document.querySelector('progress').value=done.length
 $('list').innerHTML=visible().map(b=>'<button data-id="'+b.id+'" class="'+(choice===b.id?'selected':'')+'"><span class="num '+(done.includes(b.id)?'done':'')+'">'+(done.includes(b.id)?'✓':num(b.id))+'</span>'+esc(b.title)+'</button>').join('')||'<p>Không có bài phù hợp.</p>'
}
function setOverlay(mode,title='',msg='',btnText=''){
 const ov=$('termOverlay')
 if(mode==='hide'){ov.hidden=true;return}
 ov.hidden=false
 $('termSpin').hidden=mode!=='loading'
 $('termTitle').textContent=title
 $('termMsg').textContent=msg
 const btn=$('termStart')
 btn.hidden=!btnText
 if(btnText)btn.textContent=btnText
}
function syncOverlay(){
 if(busy)return
 if(active===choice){setOverlay('hide');return}
 const b=bank[choice-1]
 const title=active?'Terminal đang chạy bài '+num(active):'Lab '+num(choice)+(b?' · '+b.title:'')
 const msg=active?'Bạn vẫn có thể đọc đề bên trái. Bấm bên dưới để chuyển terminal sang bài '+num(choice)+'.':'Đọc đề bên trái rồi bấm dựng lab để mở terminal thực hành.'
 setOverlay('idle',title,msg,'▶ Dựng bài '+num(choice))
}
$('termStart').onclick=()=>change('new')
function display(id){
 choice=id
 const b=bank[id-1]
 list()
 document.body.classList.remove('drawer','terminal')
 paper.innerHTML='<div class="eyebrow">Lab '+num(id)+' · '+esc(b.topic)+'</div><h1>'+esc(b.title)+'</h1><b id="passed" class="pass">'+(done.includes(id)?'✓ Đã từng đạt':'')+'</b><p class="goal">'+esc(b.q)+'</p><p class="muted">Bấm từng bước để mở gợi ý lệnh. Điểm dựa trên trạng thái thật của node.</p>'+b.steps.map(([title,,hint],i)=>'<details id="step'+i+'"><summary><span>'+(i+1)+'.</span>'+esc(title)+' · Gợi ý</summary><pre>'+esc(hint)+'</pre></details>').join('')+'<p class="muted">Node Docker đặc quyền dùng riêng cho bài này. Chỉ gõ lệnh tin cậy. Reset hoặc đổi bài sẽ xóa node cùng tệp tạm, giữ thành tích đã đạt.</p>'
 paper.scrollTop=0
 footer.innerHTML=(active===id?'<button id="clean">Dọn bài</button><button id="init">Reset bài</button><button class="primary" id="verify">Kiểm tra</button>':'<button class="primary" id="init">Dựng bài '+num(id)+'</button>')+(id<12?'<button id="next">Tiếp →</button>':'')
 $('init').disabled=busy
 if($('clean'))$('clean').disabled=busy
 if($('verify'))$('verify').disabled=busy
 $('init').onclick=()=>change('new')
 if($('next'))$('next').onclick=()=>display(id+1)
 if($('verify'))$('verify').onclick=()=>verify()
 if($('clean'))$('clean').onclick=()=>change('clean')
 $('session').textContent=busy?'Đang dựng bài…':active?'Terminal · bài '+num(active):'Chưa dựng bài'
 $('connect').disabled=busy||!active
 $('conn').textContent=busy?'Đang khởi tạo…':!active?'Chưa mở':ws?.readyState===1?'Đã kết nối':'Đang kết nối'
 if(!busy&&active!==id)report(active?'Terminal vẫn ở bài '+num(active)+'. Dựng bài mới để chuyển.':'Bấm Dựng bài để bắt đầu.')
 term.options.disableStdin=busy||active!==id;clearTimeout(timer);if(!busy&&active===id)schedule(100)
 syncOverlay()
}
async function waitReady(targetId){
 while(true){
  const x=await (await fetch('/state')).json()
  if(x.status==='ready'){if(x.failure)toast(x.failure);return x}
  setOverlay('loading','Đang dựng bài '+num(targetId),x.status+'… (bạn có thể đọc đề bên trái trong lúc chờ)')
  report(x.status+'…')
  await new Promise(r=>setTimeout(r,1500))
 }
}
async function change(action){
 if(busy)return
 if(active&&!confirm('Xóa node cka-rescue và dữ liệu của bài '+num(active)+'? Điểm đã lưu và các lab cũ vẫn giữ nguyên.'))return
 clearTimeout(timer);busy=true
 const targetId=choice
 $('init').disabled=true
 if($('clean'))$('clean').disabled=true
 if($('verify'))$('verify').disabled=true
 $('connect').disabled=true
 $('conn').textContent='Đang khởi tạo…'
 $('session').textContent=action==='clean'?'Đang dọn bài…':'Đang dựng bài '+num(targetId)+'…'
 setOverlay('loading',action==='clean'?'Đang dọn môi trường':'Đang dựng bài '+num(targetId),'Đang khởi tạo node thực hành… (bạn có thể đọc đề bên trái trong lúc chờ)')
 try{
 await call('drill-'+action,{id:targetId,previous:active})
 ws?.close();ws=null;term.reset()
 await waitReady(targetId)
 const v=await call('drill-bank')
 node=v.node
 active=v.active;done=v.done;busy=false;ws?.close();ws=null;term.reset();display(choice)
 if(active){connect();report('Đã dựng bài '+num(active)+'. Tự gõ lệnh và chờ kết quả sau Enter.')}
 else report('Đã dọn môi trường. Bấm Dựng bài để bắt đầu bài mới.')
 }catch(e){toast(e.message+' Tải lại trang để đồng bộ.')}
 finally{busy=false;display(choice)}
}
$('list').onclick=e=>{const b=e.target.closest('button');if(b)display(+b.dataset.id)}
for(const k of ['topics','filter','find'])$(k).oninput=list
$('connect').onclick=connect
$('menu').onclick=()=>document.body.classList.toggle(innerWidth<=1000?'drawer':'collapsed')
$('random').onclick=()=>{const pool=visible().filter(x=>x.id!==choice);if(pool.length)display(pool[Math.floor(Math.random()*pool.length)].id)}
$('showShell').onclick=()=>{document.body.classList.add('terminal');resize();term.focus()}
$('showLesson').onclick=()=>document.body.classList.remove('terminal')
const [entry,mode]=location.hash.slice(1).split('/')
const requested=/^bai-\d+$/.test(entry)?Number(entry.slice(4)):0
async function init(){
 try{
 if(location.hash){
   history.replaceState(null,'','/')
   if(/^[a-f0-9]{64}$/.test(entry)){
     await call('login',{key:entry})
     if(mode==='catalog')return location.replace('http://127.0.0.1:30080/labs.html')
   }
 }
 const r=await fetch('/state')
 if(!r.ok)throw Error('Mở bằng Mo Lab Nang Cao.cmd để đăng nhập.')
 const state=await r.json()
 if(state.exam)throw Error('Nộp lượt thi đang làm rồi mở lại trang.')
 const v=await call('drill-bank')
 node=v.node;bank=v.list;active=v.active;done=v.done
 for(const name of new Set(bank.map(b=>b.topic)))$('topics').add(new Option(name,name))
 $('welcome').hidden=true
 const initialId=bank[requested-1]?requested:active||bank.find(b=>!done.includes(b.id))?.id||1
 if(state.status!=='ready'){
  busy=true
  display(initialId)
  setOverlay('loading','Đang dựng môi trường lab',state.status+'… (bạn có thể đọc đề bên trái trong lúc chờ)')
  await waitReady(initialId)
  const v2=await call('drill-bank')
  node=v2.node;active=v2.active;done=v2.done;busy=false
  display(choice)
  if(active){connect();report('Đã dựng xong bài '+num(active)+'.')}
 }else{
  display(initialId)
  if(active){connect();if(choice===active)report('Đã mở lại bài '+num(active)+'.')}
 }
 }catch(e){$('boot').textContent=e.message;document.querySelector('.loader').hidden=true}
}
init()
