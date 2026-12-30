const $=id=>document.getElementById(id),paper=document.querySelector('article'),footer=document.querySelector('footer')
const esc=s=>s.replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;'),num=i=>String(i).padStart(3,'0')
let bank=[],done=[],active=0,choice=1,busy=false,ws,timer,tip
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
 const r=await fetch('/'+path,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(d)})
 const v=await r.json()
 if(!r.ok)throw Error(v.error||'Hãy mở lại KubeLab.')
 return v
}
function connect(){
 if(!active)return
 ws?.close();term.reset()
 const sock=ws=new WebSocket('ws://'+location.host+'/shell/cka-drills')
 sock.binaryType='arraybuffer'
 sock.onmessage=e=>{if(ws===sock)term.write(new Uint8Array(e.data))}
 sock.onopen=()=>{resize();$('conn').textContent='Đã kết nối';term.focus()}
 sock.onclose=()=>{if(ws===sock)$('conn').textContent='Đã ngắt'}
}
$('shell').addEventListener('paste',e=>{e.preventDefault();e.stopImmediatePropagation();toast('Bạn hãy tự gõ lệnh để luyện nhớ.')},true)
term.onData(data=>{
 if(ws?.readyState!==1||busy||choice!==active)return
 ws.send(JSON.stringify({data}))
 if(data.includes('\r'))schedule()
})
function schedule(){
 clearTimeout(timer)
 const id=active
 timer=setTimeout(()=>{if(id&&active===id&&!busy)verify(true)},1200)
}
async function verify(auto=false){
 const id=active
 if(!id||busy)return
 try{
  const v=await call('drill-verify',{id})
  if(active!==id||busy)return
  done=v.done
  report(v.result?'✓ Bài '+num(id)+' đạt · Đã lưu kết quả':'Bài '+num(id)+' chưa đạt. Kiểm tra tên, loại tài nguyên và các trường trong đề.',v.result)
  if(v.result){list();if(choice===id){$('passed').textContent='✓ Đã đạt';if(!auto)toast('✓ Đã đạt')}}
 }catch(e){if(!auto)toast(e.message)}
}
function visible(){
 const query=$('find').value.toLowerCase().trim(),mode=$('filter').value
 return bank.filter(b=>(!$('topics').value||b.topic===$('topics').value)&&(!mode||(mode==='fix'?b.fix:mode==='done'?done.includes(b.id):!done.includes(b.id)))&&(num(b.id)+' '+b.title+' '+b.q).toLowerCase().includes(query))
}
function list(){
 $('stats').textContent=done.length+' / 100 bài đạt'
 document.querySelector('progress').value=done.length
 $('list').innerHTML=visible().map(b=>'<button data-id="'+b.id+'" class="'+(choice===b.id?'selected':'')+'"><span class="num '+(done.includes(b.id)?'done':'')+'">'+(done.includes(b.id)?'✓':num(b.id))+'</span>'+esc(b.title)+'</button>').join('')||'<p>Không có bài phù hợp.</p>'
}
function display(id){
 if(busy)return
 choice=id
 const b=bank[id-1]
 list()
 document.body.classList.remove('drawer','terminal')
 paper.innerHTML='<div class="eyebrow">Lab '+num(id)+' · '+esc(b.topic)+'</div><h1>'+esc(b.title)+'</h1><b id="passed" class="pass">'+(done.includes(id)?'✓ Đã đạt':'')+'</b><p class="goal">'+esc(b.q)+'</p><div class="targetInfo"><b>Namespace · cka-drills</b><p>'+(b.fix?'Có sẵn cấu hình cần sửa.':b.seed?'Có sẵn tài nguyên phụ trợ.':'Tự tạo tài nguyên theo yêu cầu.')+' Chấm các trường cấu hình trên API sau khi bạn gõ lệnh. Có thể dùng CLI hoặc YAML.</p></div><details><summary>Gợi ý</summary><p>'+esc(b.hint)+'</p></details><details><summary>Xem lời giải</summary>'+(b.cli?'<pre>'+esc(b.cli)+'</pre>':'')+'<pre>'+esc(b.solution)+'</pre></details><p class="muted">Khi đổi bài, hệ thống sẽ hỏi trước khi xóa dữ liệu tạm của vùng 100 lab. Điểm được giữ lại.</p>'
 paper.scrollTop=0
 footer.innerHTML=(active===id?'<button id="clean">Dọn bài</button><button id="init">Làm lại</button><button class="primary" id="verify">Kiểm tra</button>':'<button class="primary" id="init">Dựng bài '+num(id)+'</button>')+(id<100?'<button id="next">Tiếp →</button>':'')
 $('init').onclick=()=>change('new')
 if($('next'))$('next').onclick=()=>display(id+1)
 if($('verify'))$('verify').onclick=()=>verify()
 if($('clean'))$('clean').onclick=()=>change('clean')
 $('session').textContent=active?'Terminal · bài '+num(active):'Chưa dựng bài'
 $('connect').disabled=!active
 $('conn').textContent=!active?'Chưa mở':ws?.readyState===1?'Đã kết nối':'Đang kết nối'
 if(active!==id)report(active?'Terminal vẫn ở bài '+num(active)+'. Dựng bài mới để chuyển.':'Bấm Dựng bài để bắt đầu.')
 term.options.disableStdin=active!==id
}
async function change(action){
 if(busy)return
 if(active&&!confirm('Dọn namespace cka-drills và tệp terminal của bài '+num(active)+'? Điểm đã lưu và các lab cũ vẫn giữ nguyên.'))return
 clearTimeout(timer);busy=true
 $('welcome').hidden=false;$('boot').textContent='Đang chuẩn bị namespace cka-drills…'
 try{
 const v=await call('drill-'+action,{id:choice,previous:active})
 active=v.active;done=v.done;busy=false;ws?.close();ws=null;term.reset();display(choice)
 if(active){connect();report('Đã dựng bài. Tự gõ lệnh và chờ kết quả sau Enter.')}
 }catch(e){toast(e.message+' Tải lại trang để đồng bộ.')}
 finally{busy=false;$('welcome').hidden=true}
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
   history.replaceState(null,'','/drills')
   if(/^[a-f0-9]{64}$/.test(entry)){
     await call('login',{key:entry})
     if(/^[a-f0-9]{64}$/.test(mode))return location.replace('http://127.0.0.1:8873/#'+mode+'/catalog')
   }
 }
 const r=await fetch('/state')
 if(!r.ok)throw Error('Mở bằng Mo 100 Lab CKA.cmd để đăng nhập.')
 const state=await r.json()
 if(state.exam)throw Error('Nộp lượt thi đang làm rồi mở lại trang.')
 if(state.status!=='ready'){$('boot').textContent=state.status;return setTimeout(init,2000)}
 const v=await call('drill-bank')
 bank=v.list;active=v.active;done=v.done
 for(const name of new Set(bank.map(b=>b.topic)))$('topics').add(new Option(name,name))
 $('welcome').hidden=true
 display(bank[requested-1]?requested:active||bank.find(b=>!done.includes(b.id))?.id||1)
 if(active){connect();if(choice===active)report('Đã mở lại bài '+num(active)+'.')}
 }catch(e){$('boot').textContent=e.message;document.querySelector('.loader').hidden=true}
}
init()
