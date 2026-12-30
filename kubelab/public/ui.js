const $=s=>document.querySelector(s),el=id=>document.getElementById(id)
const icon=k=>'<i data-lucide="'+k+'"></i>',icons=()=>lucide.createIcons()
const esc=s=>String(s).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;')
const btn=(act,label,cls='',extra='')=>'<button class="'+cls+'" data-do="'+act+'" '+extra+'>'+label+'</button>'
const dialog=$('dialog'),paper=$('article')
let S,answer=null,feedback=null,ws,term,fit,tick,offset=0,showing=-1,busy=false,toastTimer
const lab=()=>S.labs[S.lesson]
const scope=()=>S.exam?'cka-mock':'cka-study'
const fmt=n=>String(n).padStart(2,'0')
const message=t=>{clearTimeout(toastTimer);el('toast').hidden=false;el('toast').textContent=t;toastTimer=setTimeout(()=>el('toast').hidden=true,3400)}
const modal=(title,body)=>{el('modal').innerHTML='<div class="pair"><h2>'+title+'</h2>'+btn('close',icon('x'),'','aria-label="Đóng"')+'</div>'+body;icons();if(!dialog.open)dialog.showModal()}
async function request(path,data){
 const r=await fetch('/'+path,data===undefined?{}:{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)})
 const x=await r.json()
 if(!r.ok)throw Error(x.error)
 return x
}
function assign(s){S=s;offset=S.now-Date.now()}
function layout(){
 if(!term||!el('shell').offsetWidth)return
 fit.fit()
 if(ws?.readyState===1)ws.send(JSON.stringify({cols:term.cols,rows:term.rows}))
}
function openTerm(){
 if(!term){
 term=new Terminal({fontSize:innerWidth<760?13:15,fontFamily:'Consolas,"Cascadia Mono",monospace',cursorBlink:true,cursorStyle:'bar',lineHeight:1.28,scrollback:5000,theme:{background:'#101827',foreground:'#e1eaff',cursor:'#82e4d2',selectionBackground:'#375175',blue:'#81a9ff',green:'#76ddbc',cyan:'#73cefe',brightBlue:'#97baff',brightCyan:'#7cdeed',brightGreen:'#6fe0a8'}})
 fit=new FitAddon.FitAddon();term.loadAddon(fit);term.open(el('shell'))
 stepTicks.attach(term)
 const sendData=data=>{if(ws?.readyState===1)ws.send(JSON.stringify({data}))}
 term.onData(window.engTerm?window.engTerm.createFilter(sendData):sendData)
 window.engTerm?.mountToggle(document.querySelector('.bartop'))
 term.attachCustomKeyEventHandler(e=>{if(e.ctrlKey&&e.key.toLowerCase()==='c'&&term.hasSelection()){if(e.type==='keydown')navigator.clipboard.writeText(term.getSelection());return false}return true})
 new ResizeObserver(()=>requestAnimationFrame(layout)).observe(el('shell'))
 }else {if(ws){ws.onclose=null;ws.close()}term.reset()}
 const conn=el('conn')
 conn.className='';conn.textContent='Kết nối…';el('context').textContent=scope()
 const sock=new WebSocket('ws://'+location.host+'/shell/'+scope())
 ws=sock;sock.binaryType='arraybuffer'
 sock.onmessage=e=>{if(ws===sock)term.write(new Uint8Array(e.data))}
 sock.onopen=()=>{conn.className='live';conn.textContent='Đã kết nối';layout()}
 sock.onclose=()=>{conn.className='';conn.innerHTML=btn('reconnect','Kết nối lại')}
}
function code(text,i,lang='Bash'){
 return '<div class="cmd"><div class="cmdrow">'+icon('terminal')+lang+'</div><pre>'+esc(text)+'</pre></div>'
}
function sidebar(){
 const e=S.exam,done=e?e.marked:S.done,arr=e?S.tasks:S.labs,idx=e?e.index:S.lesson
 el('progress').innerHTML='<div class="pair">'+(e?'<b class="clock"></b>':'<b>Tiến độ học</b>')+'<small>'+done.length+' / '+arr.length+(e?' câu':' bài')+'</small></div><div class="bar"><div style="width:'+done.length/arr.length*100+'%"></div></div>'
 let last='',body=''
 arr.forEach((t,i)=>{
  const group=e?'Đề thực hành 01':t.group
  if(group!==last){body+='<h4>'+group+'</h4>';last=group}
  body+=btn('goto','<span class="num '+(done.includes(i)?'done':'')+'">'+(done.includes(i)?icon('check'):fmt(i+1))+'</span>'+esc(t.title)+(e?.flags.includes(i)?icon('flag'):''),idx===i?'selected':'','data-i="'+i+'"')
 })
 el('list').innerHTML=body
 el('sidefoot').innerHTML=e?btn('submit',icon('send')+'Nộp bài'):btn('reset',icon('rotate-ccw')+'Học lại từ đầu')
 $('#learn').className=e?'':'active';$('#mock').className=e?'active':'';$('#history').disabled=!!e
 requestAnimationFrame(()=>{const b=$('#list .selected'),l=el('list');if(b&&(b.offsetTop-l.scrollTop>b.offsetHeight+l.clientHeight||b.getBoundingClientRect().top<l.getBoundingClientRect().top))b.scrollIntoView({block:'nearest'})})
}
function draw(scroll=true){
 const e=S.exam,i=e?e.index:S.lesson,t=e?S.tasks[i]:lab()
 sidebar()
 let body='<div class="pair"><div class="eyebrow">'+(e?'Câu ':'Lab ')+fmt(i+1)+' &nbsp;/&nbsp; '+(e?S.tasks:S.labs).length+'</div><div class="meta">'+icon(e?'award':'clock')+(e?t.points+' điểm':t.min+' phút')+'</div></div><h1>'+esc(t.title)+'</h1>'
 if(!e){
 body+='<p class="goal">'+esc(t.goal)+'</p>'
 if(!i)body+='<div class="pair">'+btn('setup',icon('monitor-cog')+'Hướng dẫn cài từ đầu','outline')+'</div>'
 if(i===16)body+='<p><a href="/kubeadm">Mở 13 lab kubeadm thực hành trên 3 node</a></p>'
  body+=teacher.topic('k',i)+'<details class="concept"><summary>'+icon('book-open')+' '+esc(notes[i][0])+'</summary><p>'+esc(notes[i][1])+'</p></details>'
  body+=t.steps.map((s,j)=>'<div class="step"><div class="row"><span class="num">'+(j+1)+'</span>'+esc(s.name)+'</div>'+teacher.hint('k',i,j,code(s.code,j)+'<p>'+esc(s.look)+'</p>')+'</div>').join('')
 body+='<div class="stretch"><b>Tự thử</b> · '+esc(notes[i][2])+'</div>'
  body+='<div class="quiz"><div class="eyebrow">'+icon('circle-help')+'Kiểm tra nhanh</div><strong>'+esc(t.question)+'</strong>'+t.answers.map((a,j)=>btn('answer',icon(answer===j?'circle-dot':'circle')+esc(a),answer===j?'picked':'','data-i="'+j+'"')).join('')+'</div><div id="feedback"></div><small>Video liên quan · '+esc(t.source)+'</small>'
 el('tip').innerHTML='Dùng <b>k</b> thay cho <b>kubectl</b>. Bấm <b>Gợi ý</b> nếu cần xem lệnh của một bước. Ctrl+C dừng lệnh.'
 }else{
 body+='<p class="muted">'+esc(t.domain)+'</p><h3>Environment</h3><p>Context & namespace &nbsp;<code>cka-mock</code></p><h3>Task</h3><p class="goal">'+esc(t.body)+'</p>'+btn('flag',icon('flag')+(e.flags.includes(i)?'Bỏ cờ':'Đặt cờ'),'outline')+' '+btn('mark',icon('check')+(e.marked.includes(i)?'Đã làm':'Đánh dấu đã làm'),e.marked.includes(i)?'primary':'outline')+'<p class="muted" style="margin-top:20px">Chấm theo trạng thái tài nguyên lúc nộp, kể cả khi chưa đánh dấu đã làm.</p>'
 el('tip').innerHTML='Đồng hồ vẫn chạy khi đóng trang. Tất cả câu dùng namespace <b>cka-mock</b>.'
 }
 paper.innerHTML=body
 if(!e)stepTicks.paint()
 if(scroll)paper.scrollTop=0
 const completed=S.done.includes(i)
 $('footer').innerHTML=btn('prev',icon('chevron-left'),'outline','title="Bài trước" '+(!i?'disabled':''))+(e?btn('submit','Nộp bài','outline')+btn(i===S.tasks.length-1?'submit':'next',i===S.tasks.length-1?'Hoàn tất':'Câu sau '+icon('chevron-right'),'primary'):btn('check',icon('list-checks')+'Kiểm tra',completed?'outline':'primary')+btn('next',i===S.labs.length-1?'Thi thử':'Bài tiếp '+icon('chevron-right'),completed?'primary':'outline'))
 if(!e&&feedback)displayFeedback()
 icons();clock()
}
function displayFeedback(){
 const f=el('feedback')
 f.innerHTML='<div class="feedback '+(feedback.ok?'good':'')+'">'+icon(feedback.ok?'circle-check':'info')+'<span><b>'+(feedback.ok?'Hoàn thành! ':'')+'</b>'+esc(feedback.message)+'</span></div>'
}
async function navigate(i){
 if(S.exam){if(i>=S.tasks.length)return submit();assign(await request('mark',{i}))}
 else{if(i>=S.labs.length)return exam();assign(await request('practice',{i}))}
 answer=feedback=null;document.body.classList.remove('drawer','terminal');draw()
}
function clock(){
 if(!S?.exam){if(!$('#mock svg')){$('#mock').innerHTML=icon('timer')+'Thi thử';icons()}return}
 const left=Math.max(0,Math.ceil((S.exam.end-Date.now()-offset)/1000)),c=$('.clock')
 const time=fmt(Math.floor(left/3600))+':'+fmt(Math.floor(left/60)%60)+':'+fmt(left%60)
 if(c)c.textContent=time
 if(el('mobileClock'))el('mobileClock').textContent=time
 $('#mock').textContent=time
 if(!left&&!busy){request('state').then(x=>{if(!x.exam&&S.exam){assign(x);draw();openTerm();review(0)}}).catch(()=>{})}
}
function exam(){
 if(S.exam)return submit()
 modal('Thi thử CKA','<p><b>17 câu thực hành · 120 phút · Đạt từ 66/100</b></p><p>Đề tự soạn bằng tiếng Anh. Dùng terminal để tạo và sửa tài nguyên trên một cụm K3s một node. Không có gợi ý hay nút chạy mẫu trong lúc làm.</p><p>Đề luyện tập tập trung vào thao tác trong namespace. Bạn không cần cài lại control plane hay can thiệp vào máy thật.</p><p>Đồng hồ tiếp tục chạy khi đóng tab. Hãy giữ máy và Docker hoạt động. Bắt đầu lượt mới sẽ làm sạch riêng vùng thi thử. Lịch sử điểm và khu vực học vẫn được giữ.</p>'+btn('start','Bắt đầu thi','primary'))
}
function submit(){modal('Nộp bài thi?','<p>Đã đánh dấu làm '+S.exam.marked.length+'/17 câu và đặt cờ '+S.exam.flags.length+' câu. Hãy đợi các Pod Ready trước khi nộp. Sau khi nộp, kết quả sẽ được lưu vào lịch sử.</p>'+btn('finish','Nộp và chấm điểm','primary')+' '+btn('close','Làm tiếp','outline'))}
function showHistory(){
 if(S.exam)return
 modal('Lịch sử thi thử',S.history.length?S.history.map((h,j)=>'<div class="pair"><div><b>'+h.score+'/100 · '+(h.score>=66?'Đạt':'Chưa đạt')+'</b><p class="muted">'+new Date(h.start).toLocaleString('vi-VN')+' · '+Math.ceil((h.submitted-h.start)/60000)+' phút</p></div>'+btn('review','Xem lại','outline','data-i="'+j+'"')+'</div>').join(''):'<p>Chưa có bài đã nộp. Kết quả và từng tiêu chí chấm được lưu trên máy này.</p>'+btn('exam','Thi thử','primary'))
}
async function review(i){
 const h=S.history[i],{solutions}=await request('solutions',{})
 teacher.reviewed(h.start)
 modal(h.score+'/100 · '+(h.score>=66?'Đạt':'Chưa đạt'),'<p>Mở từng câu để xem tiêu chí và cách làm tham khảo.</p>'+h.scores.map((s,j)=>'<details><summary>'+fmt(j+1)+' · '+esc(S.tasks[j].title)+' &nbsp; '+s.score+'/'+S.tasks[j].points+'</summary><p>'+esc(S.tasks[j].body)+'</p>'+s.checks.map(c=>'<p>'+(c.pass?'✓':'×')+' '+esc(c.text)+' · '+(c.pass?c.points:0)+'/'+c.points+'</p>').join('')+code(solutions[j])+'</details>').join(''))
 dialog.scrollTop=0
}
function setup(){
 modal('Cài đặt từ đầu trên Windows','<p>Máy hiện tại đã được chuẩn bị. Dùng hướng dẫn này để hiểu từng lớp hoặc tự dựng lại trên một máy mới. Lệnh PowerShell chạy ở Windows, lệnh Bash chạy trong terminal của bài.</p>'+
 '<h3>1 · Bật ảo hóa và WSL 2</h3><p>Mở Task Manager → Performance → CPU. Kiểm tra Virtualization đã Enabled. Mở PowerShell với quyền quản trị và kiểm tra WSL.</p>'+code('wsl --status\nwsl --version',undefined,'PowerShell')+'<p>Nếu chưa cài, chạy <code>wsl --install</code> rồi khởi động lại máy. Dùng <code>wsl --update</code> để cập nhật. WSL 2 cung cấp môi trường Linux cho Docker Desktop.</p>'+
 '<h3>2 · Cài Docker Desktop và Node.js</h3><p>Tải <a target="_blank" href="https://docs.docker.com/desktop/setup/install/windows-install/">Docker Desktop</a> và <a target="_blank" href="https://nodejs.org/en/download">Node.js 24 LTS</a>. Chọn WSL 2, dùng Linux containers và mở Docker Desktop. Không cần bật Kubernetes tích hợp.</p>'+code('docker context ls\ndocker --context desktop-linux version\nnode -v\nnpm -v',undefined,'PowerShell')+'<p>Docker phải có cả Client và Server. Nếu thiếu Server, chờ Docker chạy xong. Nếu PowerShell chặn npm, dùng npm.cmd.</p>'+
 '<h3>3 · Khởi chạy KubeLab</h3><p>Giải nén bộ mã nguồn vào thư mục riêng. Mở <b>Mo CKA Lab.cmd</b> tại đó. Lần đầu cần Internet để tải thư viện và image. Trình mở tự khởi động máy chủ cục bộ ở 127.0.0.1 cổng 8871.</p><p>Muốn làm lần lượt bằng tay, mở PowerShell tại thư mục mã nguồn và chạy các lệnh dưới. Bỏ qua bước này khi KubeLab đang hoạt động.</p>'+code('npm.cmd ci --omit=dev --ignore-scripts\ndocker --context desktop-linux build -t cka-terminal:local terminal\nnode engine.mjs\n& ".\\Mo CKA Lab.cmd"',undefined,'PowerShell')+
 '<h3>4 · Xác minh K3s</h3><p>Docker chạy một container đặc quyền tên cka-control cho Kubernetes và một container riêng cho Bash. Tài khoản candidate có quyền quản lý namespace học. Không gắn thư mục cá nhân hoặc Docker socket vào terminal.</p>'+code('docker --context desktop-linux ps --filter label=cka.lab=local\ndocker --context desktop-linux exec cka-control kubectl get nodes',undefined,'PowerShell')+'<p>Đợi cka-control hiển thị Ready. Nếu cổng 8871 đã được dùng bởi chương trình khác, tắt đúng chương trình đó trước khi mở lại. Tiến độ và lịch sử nằm trong .state/progress.json. Không chia sẻ thư mục .state.</p>'+
 '<details><summary>5 · Học tiếp với kubeadm trên hai máy ảo</summary><p>Tạo hai máy ảo Linux thử nghiệm riêng có tên khác nhau, mỗi máy tối thiểu 2 GiB RAM và 2 CPU. Dùng mạng riêng kết nối được giữa hai máy. Không thực hiện trên cụm KubeLab.</p><p>Trên cả hai máy, cấu hình containerd hỗ trợ CRI, đồng nhất cgroup driver với kubelet, kiểm tra swap và IP forwarding. Cài kubelet, kubeadm, kubectl cùng minor theo <a href="https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/" target="_blank">hướng dẫn cài kubeadm</a>.</p><p>Chọn CNI và dải địa chỉ Pod không trùng mạng máy. Chạy kubeadm init trên control plane với cấu hình mạng phù hợp CNI. Cấu hình kubeconfig cho quản trị viên, cài CNI và chạy lệnh kubeadm join do init in ra trên worker. Token là bí mật.</p><p>Kiểm tra <code>kubectl get nodes</code> và <code>kubectl get pods -A</code>. Nếu node NotReady, xem describe node, trạng thái CNI và nhật ký kubelet. <a target="_blank" href="https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/create-cluster-kubeadm/">Quy trình chính thức</a></p></details>'+btn('close','Vào bài học','primary'))
}
function showTerminal(on){
 document.body.classList.toggle('terminal',on);document.body.classList.remove('drawer')
 requestAnimationFrame(()=>{layout();if(on)term?.focus()})
}
function help(){
 modal('Cách học với KubeLab','<p><b>1.</b> Đọc mục tiêu. Tự gõ lệnh trong terminal, nhấn Enter rồi chờ dấu ✓. Khi luyện tập, terminal không nhận lệnh dán.</p><p><b>2.</b> Đối chiếu kết quả với lời giải thích. Các lab dùng chung namespace cka-study nên có thể sử dụng tài nguyên từ bài trước. Nếu thấy AlreadyExists, kiểm tra tài nguyên đang có rồi tiếp tục.</p><p><b>3.</b> Trả lời câu hỏi cuối bài để tự kiểm tra khi đã đủ các bước. Hệ thống chấm tài nguyên hoặc tệp đầu ra. Có thể chuyển bài trước khi đạt.</p><p><b>4.</b> Nút Thi thử tạo khu vực cka-mock riêng. Mọi lệnh bạn nhập là lệnh thật trên máy lab. Không nhập mật khẩu cá nhân, không mở cổng ứng dụng ra Internet.</p><p>Đóng tab không dừng Docker. Khi mở lại, dùng Mo CKA Lab.cmd. Dùng Ctrl+C để ngắt lệnh, hoặc Ctrl+C khi đang chọn văn bản để sao chép. Bấm Escape để thu nhỏ terminal.</p>')
}
async function action(a,i,b){
 switch(a){
 case 'close':dialog.close();return
 case 'setup':return setup()
 case 'exam':return exam()
 case 'goto':return navigate(i)
 case 'prev':return navigate((S.exam?.index??S.lesson)-1)
 case 'next':return navigate((S.exam?.index??S.lesson)+1)
 case 'answer':
  answer=i;feedback=null;el('feedback').innerHTML=''
  document.querySelectorAll('.quiz button').forEach((v,j)=>{v.classList.toggle('picked',j===i);v.innerHTML=icon(j===i?'circle-dot':'circle')+esc(lab().answers[j])});icons();stepTicks.grade();return
 case 'check':
  feedback=await request('check',{i:S.lesson,answer})
  if(feedback.done)S.done=feedback.done
  draw(false);paper.scrollTop=paper.scrollHeight;return
 case 'reset':
  return modal('Học lại từ đầu?','<p>Thao tác này sẽ xóa bài làm, tệp terminal và tiến độ trong khu vực cka-study. Lịch sử thi thử và video vẫn được giữ.</p>'+btn('wipe','Xóa và học lại','outline warn')+btn('close','Hủy'))
 case 'wipe':case 'start':case 'finish':{
  const text=a==='start'?'Đang chuẩn bị đề và các tình huống lỗi…':a==='wipe'?'Đang đặt lại khu vực học…':'Đang chấm tài nguyên…'
  dialog.close();el('welcome').hidden=false;el('boot').textContent=text
  try{assign(await request(a==='start'?'start':a==='wipe'?'reset':'submit',{}))
   answer=feedback=null;document.body.classList.remove('terminal','wide','drawer')
   draw();openTerm()
   if(a==='wipe')stepTicks.clear(),stepTicks.paint()
    if(a==='finish')await review(0)
  }finally{el('welcome').hidden=true}
  return}
 case 'submit':return submit()
 case 'review':return review(i)
 case 'mark':case 'flag':assign(await request('mark',{key:a==='mark'?'marked':'flags',i:S.exam.index}));draw(false);return
 case 'reconnect':openTerm();return
 case 'retry':await request('retry',{});return init()
 }
}
document.addEventListener('click',async e=>{
 const b=e.target.closest('button[data-do]');if(!b||busy)return
 busy=true;const label=b.innerHTML
 if(b.dataset.do==='check'){b.disabled=true;b.textContent='Đang kiểm tra…'}
 try{await action(b.dataset.do,Number(b.dataset.i),b)}
 catch(err){if(dialog.open)modal('Chưa thực hiện được','<p>'+esc(err.message)+'</p>');else message(err.message)}
 finally{busy=false;if(b.disabled&&b.dataset.do==='check'){b.disabled=false;b.innerHTML=label}}
})
el('menu').onclick=()=>document.body.classList.toggle(innerWidth<=1000?'drawer':'collapsed')
el('learn').onclick=()=>{if(S.exam)submit();else teacher.open()}
el('nodes').onclick=()=>{if(S.exam)return message('Nộp bài thi trước khi chuyển sang kubeadm.');location.href='/kubeadm'}
el('mock').onclick=exam;el('history').onclick=showHistory;el('install').onclick=setup;el('help').onclick=help
el('clear').onclick=()=>{term?.clear();term?.focus()}
el('expand').onclick=()=>{document.body.classList.toggle('wide');layout();term?.focus()}
el('showShell').onclick=()=>showTerminal(true);el('showLesson').onclick=()=>showTerminal(false)
el('up').onclick=()=>{term.options.fontSize=Math.min(24,term.options.fontSize+1);layout()}
el('down').onclick=()=>{term.options.fontSize=Math.max(11,term.options.fontSize-1);layout()}
document.addEventListener('keydown',e=>{if(e.key==='Escape'&&!dialog.open){document.body.classList.remove('wide','drawer');layout()}})
dialog.onclick=e=>{if(e.target===dialog)dialog.close()}
async function init(){
 try{
  const key=location.hash?teacher.key:'';if(location.hash)window.history.replaceState(null,'','/')
  if(key)await request('login',{key})
  assign(await request('state'))
  if(S.status!=='ready'){
   el('boot').textContent=S.status
   if(S.status.includes('Thử lại'))el('boot').innerHTML+=btn('retry','Thử lại','primary')
   else setTimeout(init,1400)
   return
  }
  el('welcome').hidden=true
  openTerm();draw();clearInterval(tick);tick=setInterval(clock,1000);await teacher.start()
 }catch(err){el('boot').textContent=err.message;$('.loader').hidden=true}
}
init()
