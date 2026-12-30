const $=s=>document.querySelector(s)
const paths={k:'8871/',m:'8871/kubeadm',d:'8871/drills',r:'8873/'}
const norm=t=>t.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase().replaceAll('đ','d')
function start(groups){
  const list=groups.flatMap(g=>g.items.map(([title,topic],i)=>({
    id:i+1,title,topic,key:g.key,name:g.name
  })))
  let active=''
  function display(){
    const query=norm($('input').value.trim())
    const cards=$('#cards')
    cards.replaceChildren()
    for(const l of list){
      if(active && l.key!==active || $('select').value && $('select').value!==l.topic)continue
      const number=String(l.id).padStart(3,'0')
      if(!norm([l.name,l.title,l.topic,number,l.key+l.id].join(' ')).includes(query))continue
      const a=document.createElement('a')
      a.href='http://127.0.0.1:'+paths[l.key]+'#bai-'+l.id
      a.target='_blank'
      a.rel='noopener noreferrer'
      for(const [tag,t] of [['span',l.name+' · '+number+' ↗'],['b',l.title],['small',l.topic]]){
        const el=document.createElement(tag)
        el.textContent=t
        a.append(el)
      }
      cards.append(a)
    }
    $('#total').textContent=cards.childElementCount+' bài'
    if(!cards.childElementCount)cards.textContent='Không tìm thấy bài phù hợp. Hãy thử từ khóa khác.'
  }
  function choose(key){
    active=key
    for(const btn of document.querySelectorAll('nav button'))btn.setAttribute('aria-pressed',String(btn.value===key))
    const topics=new Set(list.filter(l=>!active||l.key===active).map(l=>l.topic))
    $('select').replaceChildren(new Option('Tất cả chủ đề',''))
    for(const topic of topics)$('select').add(new Option(topic,topic))
    display()
  }
  for(const g of [{key:'',name:'Tất cả',items:list},...groups]){
    const b=document.createElement('button')
    b.value=g.key
    b.textContent=g.name+' · '+g.items.length
    b.onclick=()=>choose(g.key)
    $('nav').append(b)
  }
  $('input').oninput=display
  $('select').onchange=display
  choose('')
}
fetch('/labs.json').then(r=>r.json()).then(start).catch(()=>$('#cards').textContent='Không tải được danh mục. Hãy kiểm tra webapp.')
