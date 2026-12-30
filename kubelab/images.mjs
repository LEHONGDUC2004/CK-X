import {spawn} from 'node:child_process'
import {docker} from './engine.mjs'
const ctx=['--context','desktop-linux']
export async function preload(node){
 if(!['kadm-cp','kadm-w1','kadm-w2','cka-rescue'].includes(node))throw Error('Unknown node')
 const imgs=['registry.k8s.io/pause:3.10.2','nginx:alpine','busybox:1.37']
 for(const img of imgs)await docker(['image','inspect',img,'-f','{{.Id}}']).catch(()=>docker(['pull',img],'',300000))
 const cp=argv=>spawn('docker',[...ctx,...argv],{windowsHide:true,stdio:'pipe'})
 const save=cp(['save',...imgs]),load=cp(['exec','-i',node,'ctr','-n','k8s.io','images','import','--platform','linux/amd64','-'])
 save.stdout.pipe(load.stdin);load.stdout.resume()
 load.stdin.on('error',()=>{})
 await Promise.all([save,load].map(p=>new Promise((resolve,reject)=>{
  let err=''
  p.stderr.on('data',x=>err+=x)
  p.on('error',reject)
  p.on('close',c=>c===0?resolve():reject(Error(err.slice(-350))))
 })))
}
if(process.argv[1]?.endsWith('images.mjs'))await preload(process.argv[2])
