const $ = s => document.querySelector(s)
function el(parent, tag, text, cls) {
  const n = document.createElement(tag)
  if (text != null) n.textContent = text
  if (cls) n.className = cls
  parent.append(n)
  return n
}
function fold(parent, label) {
  const d = el(parent,'details')
  el(d,'summary',label)
  return d
}
function start({weeks,lessons,guides,faults,good}) {
  const root = $('#content')
  const days = weeks.flatMap((w,i)=>w.days.map(d=>({...d,w:i})))
  let current = 0
  let completed = new Set()
  const key = 'ckx.cka.vn.v1'
  try {
    const saved = JSON.parse(localStorage.getItem(key))
    if (saved) {
      current = days[saved.day] ? saved.day : 0
      completed = new Set(saved.completed.filter(i=>days[i]))
    }
  } catch {}
  function update(){
    $('#count').textContent = completed.size+' / '+days.length+' buổi đã học'
    $('progress').value = completed.size
    $('#done').checked = completed.has(current)
    document.querySelectorAll('nav button').forEach((b,i)=>{
      b.textContent = (completed.has(i)?'✓ ':'')+(i+1)+'. '+days[i].title
      b.setAttribute('aria-current',String(i===current))
    })
    try { localStorage.setItem(key, JSON.stringify({day:current,completed:[...completed]})) }
    catch { $('article small:last-child').textContent='Trình duyệt đang chặn lưu tiến độ.' }
  }
  const groups = weeks.map((w,i)=>{
    const group = fold($('nav'),'Tuần '+(i+1)+' · '+w.title)
    w.days.forEach((d,j)=>{el(group,'button').onclick=()=>go(i*5+j)})
    return group
  })
  function render(){
    const id = Number(location.hash.slice(1))-1
    if (Number.isInteger(id) && days[id]) current=id
    const d = days[current]
    root.replaceChildren()
    el(root,'small','TUẦN '+(d.w+1)+'   /   BUỔI '+(current+1)+'   ·   '+weeks[d.w].title)
    el(root,'h1',d.title)
    el(root,'p',d.body,'note')
    if (current===0) for (const [title,...lines] of guides) {
      const item=fold(root,title)
      lines.forEach(line=>el(item,'p',line))
    }
    if (d.refs.length) el(root,'small','Mở hệ thống bằng Mo CK-X va KubeLab.cmd để dùng terminal. Tên máy, tệp và quyền có thể khác CK-X. Chỉ chạy lệnh thay đổi cụm trong lab cá nhân phù hợp.')
    for(const ref of d.refs){
      const l=lessons[ref]
      el(root,'h2',l.title)
      const link=el(root,'a','Mở lab tương ứng ↗')
      link.href='http://127.0.0.1:8871/'+(ref[0]==='m'?'kubeadm':'')+'#bai-'+ref.slice(1)
      link.target='_blank'
      link.rel='noopener noreferrer'
      el(root,'h3',l.heading)
      el(root,'p',l.why)
      if(l.note){
        const [name,body,tryIt]=l.note
        el(root,'h3',name)
        el(root,'p',body)
        el(root,'p',tryIt,'note')
      }
      el(root,'h3','Tự kiểm tra')
      el(root,'p',l.q)
      el(fold(root,'Xem câu trả lời'),'p',l.answer)
      el(root,'h3','Đọc và hiểu lệnh')
      l.steps.forEach(([title,node,code,tip,reason],j)=>{
        const box=fold(root,(j+1)+'. '+title)
        if(node)el(box,'small','Máy ví dụ · '+node)
        if(code)el(box,'pre',code)
        if(tip)el(box,'p',tip)
        if(reason && reason!==tip)el(box,'p',reason)
      })
    }
    if(d.test!=null) for(const i of [d.test,d.test+1]){
      const [label,a,b,why]=faults[i], box=el(root,'section',null,'quiz')
      el(box,'h3',label)
      const result=document.createElement('p')
      result.setAttribute('role','status')
      ;[a,b].forEach((opt,j)=>{
        el(box,'button',opt).onclick=()=>{result.textContent=(j===good[i]?'Chính xác. ':'Chưa đúng. ')+why}
      })
      box.append(result)
    }
    if(current>=28)el(root,'a',current===28?'Chọn đề thi CK-X':'Xem điểm thi').href='/'
    groups.forEach((g,i)=>g.open=i===d.w && innerWidth>780)
    $('#prev').disabled=current===0
    $('#next').textContent=current===days.length-1?'Về trang thi':'Bài tiếp →'
    $('footer').hidden=false
    update()
    $('aside').scrollTop=0
    window.scrollTo(0,0)
  }
  function go(i){location.hash=String(i+1)}
  $('#prev').onclick=()=>go(current-1)
  $('#next').onclick=()=>current===days.length-1?location.assign('/'):go(current+1)
  $('#done').onchange=e=>{
    if(e.target.checked)completed.add(current)
    else completed.delete(current)
    update()
  }
  addEventListener('hashchange',render)
  render()
}
fetch('/cka-study.json').then(r=>r.json()).then(start).catch(()=>{
  $('#content').textContent='Không tải được bài học. Hãy tải lại trang hoặc kiểm tra dịch vụ webapp.'
})
