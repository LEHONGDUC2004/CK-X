import { readFileSync, writeFileSync } from 'node:fs'
import { labs } from './lessons.mjs'
import { course } from './multi-labs.mjs'
import { labs as advanced } from './advanced.mjs'
const drills=JSON.parse(readFileSync('drills/bank.json','utf8'))
const groups=[
  ['k','Nền tảng K3s',labs,29],
  ['m','Cụm kubeadm',course,13],
  ['d','Luyện theo chủ đề',drills,100],
  ['r','Khắc phục sự cố',advanced,12]
]
const catalog=groups.map(([key,name,items,expected])=>{
  if(items.length!==expected) throw Error(name)
  return {key,name,items:items.map((x,i)=>{
    if(x.id!=null && x.id!==i+1) throw Error('Unexpected lab id '+x.id)
    if(!x.title || !(x.group||x.topic))throw Error(key+(i+1))
    return [x.title,x.group||x.topic]
  })}
})
const path='../app/public/labs.json'
const output=JSON.stringify(catalog,null,2)+'\n'
if(process.argv.includes('--check')){
  if(readFileSync(path,'utf8').replaceAll('\r\n','\n')!==output)throw Error('Run node catalog.mjs to refresh')
}else writeFileSync(path,output)
console.log('Catalog OK:',catalog.map(g=>g.items.length))
