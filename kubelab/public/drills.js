const $=id=>document.getElementById(id),paper=document.querySelector('article'),footer=document.querySelector('footer')
const esc=s=>String(s??'').replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;'),num=i=>String(i).padStart(3,'0')
const fmt=s=>esc(s).replace(/\*\*(.+?)\*\*/g,'<strong>$1</strong>').replace(/`([^`]+)`/g,'<code>$1</code>')
function renderSolution(b){
 const g=b.guide
 if(!g)return (b.cli?'<pre>'+esc(b.cli)+'</pre>':'')+'<pre>'+esc(b.solution)+'</pre>'
 const steps=(g.steps||[]).map((s,i)=>'<div class="solStep"><div class="solStepHead"><span class="solBadge">'+(i+1)+'</span><b>'+fmt(s.title)+'</b></div>'+(s.note?'<p>'+fmt(s.note)+'</p>':'')+'<pre class="solCmd">'+esc(s.cmd)+'</pre></div>').join('')
 const fields=(g.fields||[]).map(f=>'<li><code>'+esc(f.key)+'</code> — '+fmt(f.desc)+'</li>').join('')
 return '<div class="solWrap">'
  +'<div class="solSec"><h4>Mục tiêu &amp; bản chất</h4><p>'+fmt(g.summary)+'</p></div>'
  +'<div class="solSec"><h4>Các bước gõ vào terminal</h4>'+steps+'</div>'
  +'<div class="solSec"><h4>YAML chuẩn đầy đủ</h4><pre class="solYaml">'+esc(b.solution)+'</pre></div>'
  +(fields?'<div class="solSec"><h4>Giải thích các trường quan trọng</h4><ul class="solFields">'+fields+'</ul></div>':'')
  +'<div class="solSec"><h4>Kiểm tra kết quả &amp; tra nhanh khi thi</h4><pre class="solCmd">'+esc(g.verify)+'</pre><p class="solExplain">Tra nhanh cấu trúc: <code>'+esc(g.explain)+'</code></p></div>'
  +(g.pitfall?'<div class="solPitfall"><b>Bẫy hay gặp khi thi CKA:</b> '+fmt(g.pitfall)+'</div>':'')
  +'</div>'
}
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
const sendTerm=data=>{
 if(ws?.readyState!==1||busy||choice!==active)return
 ws.send(JSON.stringify({data}))
 if(data.includes('\r'))schedule()
}
term.onData(window.engTerm?window.engTerm.createFilter(sendTerm):sendTerm)
window.engTerm?.mountToggle(document.querySelector('.bartop'))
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
function buildGptPrompt(id,b){
 const setup=b.fix?'Có sẵn cấu hình bị lỗi cần sửa trong namespace cka-drills.':b.seed?'Có sẵn tài nguyên phụ trợ trong namespace cka-drills.':'Tự tạo tài nguyên mới trong namespace cka-drills.'
 return [
  'Bạn là giảng viên luyện thi Kubernetes CKA. Hãy giải thích thật chi tiết, dễ hiểu bằng tiếng Việt bài lab sau:',
  '',
  `## Bài Lab ${num(id)} · ${b.topic}: ${b.title}`,
  `- **Yêu cầu đề bài:** ${b.q}`,
  `- **Bối cảnh:** ${setup}`,
  b.hint?`- **Gợi ý:** ${b.hint}`:'',
  '',
  b.cli?`### Lệnh CLI tham khảo\n\`\`\`bash\n${b.cli.trim()}\n\`\`\`\n`:'',
  `### Lời giải chuẩn\n\`\`\`yaml\n${b.solution.trim()}\n\`\`\``,
  '',
  'Hãy giải thích cụ thể giúp mình theo từng phần:',
  '1. **Mục tiêu & bản chất bài lab:** Bài này đang kiểm tra kiến thức Kubernetes nào và ứng dụng thực tế ra sao?',
  '2. **Giải thích chi tiết từng dòng / từng trường (field) trong lời giải:** Mỗi trường (apiVersion, kind, metadata, spec, các thuộc tính con...) hoặc mỗi cờ (flag) trong lệnh có tác dụng gì? Nếu thiếu hoặc viết sai thì điều gì xảy ra?',
  '3. **Cách làm nhanh trong phòng thi CKA:** Có thể tạo nhanh bằng lệnh `kubectl` (imperative / `--dry-run=client -o yaml`) như thế nào và tra nhanh bằng `kubectl explain` ra sao?',
  '4. **Cách kiểm tra kết quả:** Nên chạy lệnh `kubectl` nào sau khi apply để chắc chắn đã đạt 100%?',
  '5. **Lỗi / bẫy hay gặp khi thi CKA** với dạng bài này.'
 ].filter(x=>x!==null&&x!==undefined).join('\n').replace(/\n{3,}/g,'\n\n').trim()
}
async function copyText(text){
 try{await navigator.clipboard.writeText(text);return true}
 catch{
  const ta=document.createElement('textarea');ta.value=text;ta.style.cssText='position:fixed;opacity:0'
  document.body.append(ta);ta.select()
  const ok=document.execCommand('copy');ta.remove();return ok
 }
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
 paper.innerHTML='<div class="eyebrow">Lab '+num(id)+' · '+esc(b.topic)+'</div><h1>'+esc(b.title)+'</h1><b id="passed" class="pass">'+(done.includes(id)?'✓ Đã đạt':'')+'</b><p class="goal">'+esc(b.q)+'</p><div class="targetInfo"><b>Namespace · cka-drills</b><p>'+(b.fix?'Có sẵn cấu hình cần sửa.':b.seed?'Có sẵn tài nguyên phụ trợ.':'Tự tạo tài nguyên theo yêu cầu.')+' Chấm các trường cấu hình trên API sau khi bạn gõ lệnh. Có thể dùng CLI hoặc YAML.</p></div><details><summary>Gợi ý</summary><p>'+esc(b.hint)+'</p></details><details><summary>Xem lời giải</summary><div class="solActions"><button type="button" id="askGpt">Copy hỏi ChatGPT chi tiết</button><button type="button" id="openGpt" class="openGpt">Copy &amp; mở ChatGPT ↗</button></div>'+renderSolution(b)+'</details><p class="muted">Khi đổi bài, hệ thống sẽ hỏi trước khi xóa dữ liệu tạm của vùng 100 lab. Điểm được giữ lại.</p>'
 $('askGpt').onclick=async()=>{
  const ok=await copyText(buildGptPrompt(id,b))
  toast(ok?'Đã copy prompt hỏi ChatGPT! Bấm Ctrl+V để dán nhé.':'Không copy được tự động, kiểm tra quyền clipboard.')
 }
 $('openGpt').onclick=async()=>{
  const prompt=buildGptPrompt(id,b)
  await copyText(prompt)
  const url='https://chatgpt.com/'+(prompt.length<3500?'?q='+encodeURIComponent(prompt):'')
  window.open(url,'_blank','noopener,noreferrer')
  toast('Đã copy prompt & mở ChatGPT trong tab mới.')
 }
 paper.scrollTop=0
 footer.innerHTML=(active===id?'<button id="clean">Dọn bài</button><button id="init">Làm lại</button><button class="primary" id="verify">Kiểm tra</button>':'<button class="primary" id="init">Dựng bài '+num(id)+'</button>')+(id<100?'<button id="next">Tiếp →</button>':'')
 $('init').disabled=busy
 if($('clean'))$('clean').disabled=busy
 if($('verify'))$('verify').disabled=busy
 $('init').onclick=()=>change('new')
 if($('next'))$('next').onclick=()=>display(id+1)
 if($('verify'))$('verify').onclick=()=>verify()
 if($('clean'))$('clean').onclick=()=>change('clean')
 $('session').textContent=busy?'Đang dựng bài…':active?'Terminal · bài '+num(active):'Chưa dựng bài'
 $('connect').disabled=busy||!active
 $('conn').textContent=busy?'Đang chuẩn bị…':!active?'Chưa mở':ws?.readyState===1?'Đã kết nối':'Đang kết nối'
 if(!busy&&active!==id)report(active?'Terminal vẫn ở bài '+num(active)+'. Dựng bài mới để chuyển.':'Bấm Dựng bài để bắt đầu.')
 term.options.disableStdin=busy||active!==id
 syncOverlay()
}
async function change(action){
 if(busy)return
 if(active&&!confirm('Dọn namespace cka-drills và tệp terminal của bài '+num(active)+'? Điểm đã lưu và các lab cũ vẫn giữ nguyên.'))return
 clearTimeout(timer);busy=true
 const targetId=choice
 $('init').disabled=true
 if($('clean'))$('clean').disabled=true
 if($('verify'))$('verify').disabled=true
 $('connect').disabled=true
 $('conn').textContent='Đang chuẩn bị…'
 $('session').textContent=action==='clean'?'Đang dọn bài…':'Đang dựng bài '+num(targetId)+'…'
 setOverlay('loading',action==='clean'?'Đang dọn namespace cka-drills':'Đang dựng bài '+num(targetId),'Đang chuẩn bị môi trường trong cka-drills… (bạn có thể đọc đề bên trái trong lúc chờ)')
 try{
 const v=await call('drill-'+action,{id:targetId,previous:active})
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
$('openRescue').onclick=async()=>{
 const tab=window.open('about:blank','_blank')
 try{
  const v=await call('open-rescue')
  if(tab)tab.location.href=v.url
  else location.href=v.url
 }catch(e){if(tab)tab.close();toast(e.message)}
}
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
