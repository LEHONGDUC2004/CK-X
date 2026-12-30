import {labs,checkLab} from './lessons.mjs'
import {tasks,grade} from './tasks.mjs'
import {cluster,prepare,run,snapshot,docker} from './engine.mjs'
import {setTimeout as wait} from 'node:timers/promises'
import assert from 'node:assert/strict'
const ns='cka-verify'
await cluster()
await prepare(ns,true)
const initial=grade(await snapshot(ns),ns)
assert.equal(initial.reduce((a,b)=>a+b.score,0),0)
console.log('Initial 0, testing exam')
for(const [i,t] of tasks.entries()){
 try {await run(ns,'set -e\n'+t.solution)}catch(e){console.log('EXAM ERR',i+1,e.message)}
}
let results
for(let j=0;j<24;j++){
 results=grade(await snapshot(ns),ns)
 if(results.every((r,i)=>r.score===tasks[i].points))break
 await wait(2500)
}
console.log('SCORE',results.reduce((a,r)=>a+r.score,0))
results.forEach((r,i)=>{if(r.score!==tasks[i].points)console.log(i+1,r.checks)})
if(results.some((r,i)=>r.score!==tasks[i].points))console.log(await run(ns,'kubectl get pods'))
await prepare(ns,true,false)
let errors=[]
for(const [i,l] of labs.entries()){
 try{
  for(const a of l.steps)await run(ns,'set -eo pipefail\n'+a.code)
  let ok=false
  for(let j=0;j<10&&!ok;j++){ok=await checkLab(i,ns);if(!ok)await wait(1500)}
  if(!ok)throw Error('check failed')
  console.log('OK',i+1)
 }catch(e){errors.push(i+1);console.log('ERROR LAB',i+1,e.message)}
}
console.log('Errors',errors)
assert.deepEqual(errors,[])
assert.equal(results.reduce((s,r)=>s+r.score,0),100)
