// Update the five hand-authored scenes and the offline interaction study from one library.
import {readFileSync,writeFileSync} from 'node:fs'
import {fileURLToPath} from 'node:url'
process.chdir(fileURLToPath(new URL('.',import.meta.url)))
const read=name=>readFileSync(name,'utf8')
const sheet=JSON.parse(read('../sprites/states.json'))
const editions=JSON.parse(read('../sprites/editions.json'))
const slots={'wood-1':1,'wood-2':0,'wood-3':2,'water-2':1,'water-3':2,'lava-2':1,'glass-2':1}
const states={heat:['warm','active']}
const icons={}
for(const key of ['water','lava','glass','wood','wisp']){
  states[key]=Object.keys(sheet[key])
  icons[key]={}
  for(const [label,id] of Object.entries(sheet[key])){
    icons[key][label]=editions[id].map(ref=>{
      const parts=ref.split('/')
      const name=parts.pop()
      const svg=read('../sprites/'+[...parts,'svg',name+'.svg'].join('/'))
      const body=svg.split('</title>')[1].split('</svg>')[0].trim().replace(/\s+id="fire"/g,' id="nib-glow"').replaceAll('url(#fire)','url(#nib-glow)')
      return '<g clip-path="url(#cellBounds)">'+body+'</g>'
    })
  }
}
const hit='<rect width="144" height="144" fill="none" pointer-events="all"/>'
const boards={}
for(const name of ['siphon','tutorial','melt','steam','dodge']){
  let board=read(name+'.svg')
    .replace(/    <clipPath id="cellBounds".*\n/,'')
    .replace('  <defs>','  <defs>\n    <clipPath id="cellBounds"><rect width="144" height="144"/></clipPath>')
    .replace(/    <clipPath id="square"[\s\S]*?(?=  <\/defs>)/,'')
    .replace(/    <g id="pane">[\s\S]*?(?=    <g id="drop">)/,'')
    .replace(/    <g id="drop">[\s\S]*?\n    <\/g>\n/,'')
    .replace('data-y="370" data-state="drop" transform="translate(614 370)"','data-y="514" data-state="falling" transform="translate(614 514)"')
    .replace(/    <g id="lava-tile">[\s\S]*?(?=  <\/defs>)/,'')
    .replace(/    <linearGradient id="fire".*\n/,'')
    .replace('data-state="melt"', 'data-state="melting"')
    .replace(/<g id="nib" transform="translate\((\d+) (\d+)\)">/, '<g id="nib" data-material="wisp" data-x="$1" data-y="$2" data-state="nib" transform="translate($1 $2)">')
  board=board.replace(/(  <g id="[^"]+" data-material="([^"]+)"[^>]*data-state="([^"]+)"[^>]*>)[\s\S]*?\n  <\/g>/g,(full,opening,key,state)=>{
    if(key==='heat')return full
    const slot=slots[opening.match(/id="([^"]+)"/)[1]]??0
    opening=opening.replace(/ data-variant="\d+"( clip-path="url\(#cellBounds\)")?/,'').replace(' transform=', ' data-variant="'+slot+'" transform=')
    let body=icons[key][state]?.[slot]??icons[key][state]?.[0]
    if(body===undefined) throw Error(name+' '+key+' '+state)
    if(state==='empty')body=''
    return opening+'\n    '+hit+'\n    '+body.trim().replace(/\n\s*/g,'\n    ')+'\n  </g>'
  })
  boards[name]=board
  writeFileSync(name+'.svg',board)
}
const page=read('preview.html.in')
  .replace('<!-- SIPHON -->',()=>boards.siphon)
  .replace('<!-- TUTORIAL -->',()=>boards.tutorial)
  .replace('/* STATES */',()=>JSON.stringify(states))
  .replace('/* ICONS */',()=>JSON.stringify(icons))
writeFileSync('preview.html',page)
