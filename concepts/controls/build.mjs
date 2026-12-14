// Package the two existing board studies and the phone UI for offline review.
import { readFileSync,writeFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
process.chdir(fileURLToPath(new URL('.',import.meta.url)))
const read=file=>readFileSync(file,'utf8')
const boards=['tutorial-17','siphon-83'].map(n=>{
  const board=read('../walls/'+n+'.svg')
  const [,left,right]=board.match(/<clipPath id="rock"><path d="M0 (\d+).*?L940 (\d+)V1672/)
  // Extend the surface and the tangents of the contour lines into both margins.
  const bg='<rect x="-1800" y="-2000" width="4600" height="4000" fill="#fdf1df"/>'
  return board.replace('<rect width="940" height="1672" fill="#fdf1df"/>',bg)
    .replaceAll('M0 '+left+'L','M-1800 '+(+left-85)+'L0 '+left+'L')
    .replaceAll('L940 '+right+'V1672H0Z','L940 '+right+'L2700 '+(+right-85)+'V1672H-1800Z')
    .replace(/M0 (\d+)C230 (\d+) 720 (\d+) 940 (\d+)/g,(_,a,b,c,d)=>
      'M-1800 '+a+'Q-230 '+(2*a-b)+' 0 '+a+'C230 '+b+' 720 '+c+' 940 '+d+'Q1160 '+(2*d-c)+' 2700 '+d)
    .replace(/<circle cx="(\d+)" cy="180" r="40" fill="#ffa11b"\/>/,(_,x)=>
      '<g transform="translate('+x+' 180)"><circle r="40" fill="#ffa11b"/><g stroke="#ee982c" stroke-width="4" stroke-linecap="round">'+
      [-70,-35,0,35,70].map(a=>'<path transform="rotate('+a+')" d="M0 -56V-'+(a%70===0?71:64)+'"/>').join('')+'</g></g>')
})
const icons={}
for(const v of ['','b','c']){
  const path='../sprites/'+(v?'variants/'+v+'/':'')+'svg/water.svg'
  icons['water'+v]=read(path).split('</title>')[1].split('</svg>')[0].trim()
}
for(const key of ['states/wood-burning','states/wood-charred','ash','ember','mglass','steam','states/wisp-charged']){
  const p=key.split('/'),name=p.pop()
  icons[name]=read('../sprites/'+[...p,'svg',name+'.svg'].join('/')).split('</title>')[1].split('</svg>')[0].trim().replaceAll('id="fire"','id="charge"').replaceAll('#fire)','#charge)')
}
const page=read('phone.html.in').replace('/* DECKS */',()=>read('decks.css')+'\n'+read('stone.css')+'\n'+read('editor.css')).replace('/* INDICATORS */',()=>read('indicators.js')+'\n'+read('stone.js')).replace('/* EDITOR */',()=>read('editor.js')).replace('/* BOARDS */',()=>JSON.stringify(boards)).replace('/* ICONS */',()=>JSON.stringify(icons))
const etching=page.replace('/* TEXTURES */',()=>read('textures.js'))
writeFileSync('room.html',etching)
writeFileSync('preview.html',read('pair.html.in').replace('/* PHONE */',()=>JSON.stringify(etching).replaceAll('</script>','<\\/script>')))
function comparison(file,field,labels,source){
  const html=read('compare.html.in')
    .replace('/* FIELD */',JSON.stringify(field))
    .replace('/* LABELS */',JSON.stringify(labels))
    .replace('/* PHONE */',()=>JSON.stringify(source).replaceAll('</script>','<\\/script>'))
  writeFileSync(file,html)
}
comparison('compare.html','deck',['Etching','Fault','Horizon'],page)
comparison('textures.html','texture',['Grain','Flecks','Slate'],etching)
