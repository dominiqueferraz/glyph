import {readFileSync as read, writeFileSync as write} from 'node:fs'
import {fileURLToPath} from 'node:url'
import assert from 'node:assert/strict'
import {makeBoard,layouts} from './walls.mjs'
process.chdir(fileURLToPath(new URL('.',import.meta.url)))
const source=read('walls.mjs','utf8').replace(/^export /gm,'')
const sprites='<clipPath id="cellBounds"><rect width="144" height="144"/></clipPath>'+
  ['wisp','wood','glass','lava','water'].flatMap(name=>
    (name==='wisp'?['']:['','b','c']).map(v=>{
      const path='../sprites/'+(v?'variants/'+v+'/':'')+'svg/'+name+'.svg'
      const body=read(path,'utf8').split('</title>')[1].split('</svg>')[0]
      return '<g id="sprite-'+name+(v?'-'+v:'')+'" clip-path="url(#cellBounds)">'+body+'</g>'
    })
  ).join('')+read('../pip/siphon.svg','utf8').match(/<g id="vent"[^>]*>[\s\S]*?<\/g>/)[0].replace(/<g id="vent"[^>]*>/,'<g id="sprite-vent">')
for(const level of Object.keys(layouts)) {
  for(const seed of [17,83]) {
    const board=makeBoard(level,seed,sprites)
    assert.equal(board,makeBoard(level,seed,sprites))
    write(level+'-'+seed+'.svg',board)
  }
}
const page=read('template.html','utf8').replace('/* GENERATOR */',()=>source).replace('/* SPRITES */',()=>JSON.stringify(sprites))
write('preview.html',page)
