// Generate standalone material faces and state art on the same 144-unit cell.
import {thermal} from './thermal.mjs'
import {mkdirSync,readFileSync,writeFileSync,readdirSync} from 'node:fs'
import {fileURLToPath} from 'node:url'
process.chdir(fileURLToPath(new URL('.',import.meta.url)))
const read = path=>readFileSync(path,'utf8')
const write = (path,data)=>writeFileSync(path,data)
const contents = svg=>svg.split('</title>')[1].split('</svg>')[0].trim()
const path = (fill,d)=>`<path fill="#${fill}" d="${d}"/>`
const line = (stroke,width,d)=>`<path fill="none" stroke="#${stroke}" stroke-width="${width}" stroke-linejoin="round" stroke-linecap="round" d="${d}"/>`
const dot = (fill,x,y,r)=>`<circle fill="#${fill}" cx="${x}" cy="${y}" r="${r}"/>`
const group = (transform,body)=>`<g transform="${transform}">${body}</g>`
const at = (x,y,s,body)=>group('translate('+x+' '+y+') scale('+s+')',body)
const star = (x,y,s,color)=>at(x,y,s,path(color,'M0 -20Q2 -2 17 0Q2 2 0 20Q-2 2 -17 0Q-2 -2 0 -20Z'))
const svg = (name,body)=>`<svg xmlns="http://www.w3.org/2000/svg" width="144" height="144" viewBox="0 0 144 144">
  <title>${name}</title>
  ${body.replace(/>\s*</g,'>\n  <')}
</svg>
`

const originals=JSON.parse(read('motifs.json'))
const editions={}
const families={}
const sources={}
function makeSet(index) {
const pick=(a,b,c)=>[a,b,c][index]
const art={...originals}
const mirror=body=>group('translate(144 0) scale(-1 1)',body)
const flip=body=>group('translate(0 144) scale(1 -1)',body)
const turn=body=>group('rotate(90 72 72)',body)
const change=body=>pick(body,mirror(body),turn(body))
const palette={
  wood: '713912 ffaf36 ba6716 ffd879',
  glass:'706879 d9d5e1 aaa3bb fffdf7',
  chalk:'907655 e9d7ae cab180 fff9de',
  stone:'484744 99988b 66665e cdcbb8',
  iron:'3d3a40 99989c 595860 e4dfd9',
  rust:'713722 cb7043 883d25 f1a564',
  ice:'466685 94b8dd 7098c0 f8fbff',
  water:'454e5d a7b4c1 798ba0 fff9ea',
  murky:'434e40 85987c 526b5c e9dfa0',
  lava:'792a18 e4531d a93013 ffcc44',
  mglass:'ad5520 f7ae42 df7c25 fff0bc',
  cooled:'383435 726863 494345 b4a393',
  cooling:'733527 ae5c3b 67392b ffa323',
  charcoal:'302c2c 5e514e 392e2c e59751',
  hot:'95351e f58231 bd4822 ffef9d',
  scorch:'382526 382526 a84020 ffe282',
  rime:'315f7e 87cde4 488cb3 efffff'
}
// A seam lies entirely inside its cell. Adjacent faces meet with no gutter.
function tile(key,draw){
  const [edge,base,dark,glint]=palette[key].split(' ')
  return `<rect width="144" height="144" fill="#${base}"/>`+draw(dark,glint,base,edge)+
    `<rect x="1.5" y="1.5" width="141" height="141" fill="none" stroke="#${edge}" stroke-width="3"/>`
}
const grain=(d,g,base,edge,i=index)=>[
  path(d,'M0 39C37 -12 124 -7 133 58C144 133 44 155 19 94C-4 37 86 4 102 58C112 97 55 111 52 76C51 61 69 53 76 69Q68 65 65 75C63 93 100 85 90 59C74 22 15 49 31 90C52 136 132 112 118 59C103 5 37 6 0 59ZM0 94Q11 130 49 144H17L0 127ZM144 91Q135 121 97 144H124L144 125Z'),
  path(d,'M0 19C62 -9 112 19 119 67C127 119 50 138 35 97Q20 89 0 124V100Q29 64 46 86C63 108 111 100 102 64C93 25 49 13 0 41ZM0 61C29 37 74 40 78 76C55 51 25 61 0 83ZM11 144C39 114 65 131 98 116Q131 103 144 63V105C115 145 54 134 35 144ZM96 0Q133 12 144 48V18L127 0Z'),
  path(d,'M0 22C19 39 57 21 63 0H81Q67 44 24 43Q8 43 0 52ZM0 70C35 42 89 62 99 0H112C106 76 26 57 0 95ZM13 144C25 75 117 77 144 5V46C116 94 46 82 30 144ZM61 144Q62 97 144 79V94Q91 107 78 144ZM101 144Q106 119 144 111V127L121 144Z')
][i]
const bands=[
 'M0 76L76 0H108L0 108ZM0 126L126 0H137L0 137Z',
 'M0 37L37 0H48L0 48ZM0 68L68 0H98L0 98ZM95 144L144 95V109L109 144Z',
 'M0 113L113 0H135L0 135ZM22 144L144 22V37L37 144ZM60 144L144 60V68L68 144Z'
]
const reflection=(d,g)=>path(d,pick('M49 144L144 49V68L68 144Z','M0 128L128 0H144L0 144Z','M0 61L61 0H84L0 84Z'))+path(g,bands[index])+
  star(...pick([103,102],[81,106],[36,35]),1.18,g)
const strata=(d,g)=>change(path(d,'M0 84L50 43L85 38L130 0H144V37L102 72L63 77L0 126ZM78 144L113 110L144 105V119L123 124L102 144Z')+path(g,'M0 46L43 16L83 0H96L50 25L0 61Z'))
const chalk=(d,g)=>pick(x=>x,flip,mirror)(path(d,'M0 22Q36 40 72 22T144 22V42Q108 24 72 42T0 42ZM0 100Q36 118 72 100T144 100V117Q108 99 72 117T0 117Z')+path(g,'M0 62Q36 80 72 62T144 62V74Q108 56 72 74T0 74Z')+dot(d,27,96,5)+dot(d,43,89,3))
const boss=(d,g)=>path(d,'M72 20L124 72L72 124L20 72Z')+
  path(g,'M72 36L108 72L72 108L36 72Z')+dot(d,72,72,15)+
  group('rotate('+pick(0,90,180)+' 72 72)',dot(d,18,18,7)+dot(d,126,126,7)+path(d,'M0 110L34 144H18L0 126Z'))
const patina=change(dot('783621',44,26,9)+dot('783621',62,16,5)+dot('783621',110,108,12)+dot('783621',89,122,6))
const flake=(d,g)=>group('rotate('+pick(0,30,15)+' 72 72)',line(g,8,'M72 19V125M26 46L118 98M26 98L118 46M59 28L72 41L85 28M59 116L72 103L85 116M29 62L45 56L42 40M102 104L99 88L115 82M29 82L45 88L42 104M102 40L99 56L115 62')+dot(d,42,22,6)+dot(d,102,122,6))
const waves=(d,g,base,edge)=>{
  const wave=y=>`M0 ${y}`+pick('q36 -21 72 0t72 0','q36 24 72 0t72 0','c60 -43 86 33 144 0')
  const reverse=pick('q-36 21 -72 0t-72 0','q-36 -24 -72 0t-72 0','c-58 33 -84 -43 -144 0')
  return path(d,wave(61)+'V144H0Z')+path(edge,wave(111)+'V144H0Z')+
    path(g,wave(20.5)+'v7'+reverse+'Z')
}
const rings=pts=>pts.map(([x,y,r])=>`<circle cx="${x}" cy="${y}" r="${r}" fill="none" stroke="#f8f8fc" stroke-width="4"/>`).join('')
const bubbles=rings(pick([[44,82,10],[64,59,5]],[[86,89,9],[103,69,5]],[[76,84,11],[53,69,6]]))
const fissures=(d,g)=>change(path(d,'M0 0H56L35 54L0 40ZM103 0H144V13L104 45L77 37ZM0 117L30 103L43 144H0ZM88 104L111 80L144 87V144H100Z')+
  path(g,'M0 64L46 70L73 0H88L65 58L100 67L144 42V59L104 75L60 92L78 144H56L45 92L0 106Z'))
const molten=(d,g)=>path(d,bands[index])+at(pick(97,79,49),pick(60,65,47),1,
  path(g,'M0 0C-2 23 -24 33 -24 50A24 24 0 0 0 24 50C24 33 1 22 0 0Z'))
Object.assign(art,{
  wood:tile('wood',grain),'wood-original':tile('wood',(...args)=>grain(...args,(index+1)%3)),
  glass:tile('glass',reflection),stone:tile('stone',strata),chalk:tile('chalk',chalk),
  iron:tile('iron',boss),rust:tile('rust',boss)+patina,ice:tile('ice',flake),
  water:tile('water',waves)+bubbles,
  murky:tile('murky',waves)+dot('dac78a',44,82,5)+dot('dac78a',61,69,3)+dot('dac78a',96,97,6),
  mglass:tile('mglass',molten),lava:tile('lava',fissures)
})

// Loose matter and plants rest on the lower cell edge. Keep their stems and
// particles in the cell even when the design changes height or lean.
function stand(body,bottom,width=1,height=1,dx=0){
  return group(`translate(${72+dx} 144) scale(${width} ${height}) translate(-72 ${-bottom})`,body)
}
const lean=body=>pick(body,mirror(body),body)
for(const [k,floor] of Object.entries({branch:132.5,fern:132,flowers:130.5,moss:125,sand:124,dust:123,flakes:128,scrap:127})){
  const base=art[k]
  art[k]=stand(lean(base),floor,pick(.95,.88,.89),pick(1,.93,.8),pick(0,3,-4))
}
// Ground each piece separately so a cluster doesn't balance on one point.
art.rubble=path('66665e',pick(
  'M7 144L14 111L41 96L66 144ZM74 144L50 92L93 62L118 81L131 144Z',
  'M10 144L16 86L53 55L84 78L70 144ZM79 144L90 101L116 94L137 144Z',
  'M6 144L21 120L41 117L48 144ZM54 144L38 95L79 71L102 111L96 144ZM103 144L110 120L135 132V144Z'))+
  path('cdcbb8',pick('M71 87L92 71L104 80L93 78ZM19 119L39 104L31 117Z','M24 87L53 64L69 75L54 74ZM98 108L113 101L118 111Z','M49 99L78 80L87 96L76 91Z'))
art.shards=path('706879',pick(
  'M8 144L19 82L46 144ZM52 144L73 47L94 144ZM101 144L129 94L135 144Z',
  'M9 144L18 99L62 144ZM69 144L37 55L94 144ZM100 144L110 86L134 144Z',
  'M10 144L35 99L57 144ZM62 144L98 62L96 144ZM102 144L132 114L125 144Z'))+
  path('d9d5e1',pick('M16 138L21 106L35 138ZM60 138L73 76L78 138ZM112 138L125 112L128 138Z','M17 138L22 111L47 138ZM73 138L57 99L84 138ZM107 138L112 110L123 138Z','M23 138L35 114L42 138ZM73 138L91 94L85 138ZM115 138L123 130L120 138Z'))+
  star(pick(109,94,49),pick(59,48,64),.78,'9388ac')
art.frost=path('7098c0',pick('M34 144L8 85L54 110L73 41L89 104L136 71L107 144Z','M24 144L15 60L56 97L86 38L94 112L129 94L115 144Z','M32 144L6 94L50 111L44 57L86 97L118 48L109 144Z'))+
  path('efffff',pick('M60 144L73 73L84 144ZM97 129L119 96L108 129Z','M74 144L82 69L86 144ZM45 126L26 81L44 100Z','M90 144L110 76L101 144ZM67 120L56 82L71 101Z'))+
  star(pick(35,114,22),pick(51,65,51),.68,'52779e')
art.fern+=path('406149','M50 144Q68 129 91 144Z')
art.flowers+=path('406149','M55 144Q72 131 90 144Z')
// Spread ash along the ledge. Leave small breaks in the powder so the
// charcoal and pale flakes stay distinct at the scale of a single cell.
art.ash=lean(stand(
  path('545458','M3 144L10 137L19 139L24 144ZM25 144L33 132L47 132L56 119L76 125L94 115L116 131L128 144ZM131 144L135 137L142 144Z')+
  path('a4a5a6','M12 139L30 126L43 128L60 115L77 123L99 112L108 123L129 135L104 133L89 139L62 132L46 139Z')+
  path('34343a','M32 122L36 107L62 116L57 130ZM80 127L87 109L105 106L112 116L101 128Z')+
  path('f27836','M34 116L47 121L52 117L59 126L47 124L34 123Z')+
  path('dcdcd6','M17 135L34 123L51 129L71 118L89 125L68 126L53 135L35 131ZM79 120L88 108L106 105L97 111L91 111ZM95 131L111 119L121 129L110 126Z')+
  pick(path('797a7e','M18 114L26 107L31 113L22 118ZM66 95L78 90L74 99L68 100ZM112 97L119 95L118 101Z'),
       path('797a7e','M33 91L46 94L37 99ZM70 110L78 101L83 107L75 112ZM121 109L131 106L129 113Z'),
       path('797a7e','M14 114L22 106L27 109L24 116ZM51 88L62 92L55 97ZM103 99L109 92L114 99Z')),
  144,pick(1,.94,.97),pick(1,.92,1.06),pick(0,3,-2)))
art.fire=stand(lean(art.fire),135,pick(1,.92,1.05),pick(1,.9,.79))
art.rope=art.rope.replaceAll('stroke-linecap="round"','stroke-linecap="butt"').replace(/<path fill="#7a401b"[\s\S]+/,s=>group('translate(0 '+pick(0,24,-24)+')',s))
art.rod+=pick('',line('343944',8,'M54 67H90M54 78H90'),line('343944',7,'M56 48H88M56 96H88'))
art.rod=group('scale(1 '+(144/132)+') translate(0 -6)',art.rod)
const float=body=>pick(body,mirror(body),at(8,6,.9,body))
for(const key of ['smoke','wet','sparks','wisp-original'])art[key]=float(art[key])
art.steam=stand(lean(art.steam),140,pick(.97,.94,.91),pick(.99,.9,.8))
art.ember=pick(art.ember,mirror(art.ember),at(10,15,.87,art.ember))
art.eye=art.eye.replace('cx="81"','cx="'+pick(81,75,66)+'"').replaceAll('cx="81"','cx="'+pick(81,75,66)+'"')
art.eye=art.eye.replace(/<path fill="#292322" d="M86[\s\S]+?(?=<path fill="none")/,s=>group('translate('+pick(0,-6,-15)+' 0)',s))
art.exit+=pick('',dot('ffa11b',29,77,4)+dot('ffa11b',115,77,4),star(72,62,.98,'fff4dc'))
art.crack=change(art.crack)
art.dart=art.dart.replace('M5 72L88 51V93Z',pick('M5 72L88 51V93Z','M5 55L85 60V85L5 91L30 72Z','M5 72L45 54L86 65V82L46 90Z'))
art.wisp=art.wisp.replace('M27 83C30 57 52 52 54 33Q61 39 60 50C77 38 82 21 77 10Q104 26 94 56',
  pick('M27 83C30 57 52 52 54 33Q61 39 60 50C77 38 82 21 77 10Q104 26 94 56',
    'M27 83C27 63 43 63 37 44Q47 45 52 54C55 34 77 34 60 12Q98 23 94 56',
    'M27 83C30 56 50 52 55 25Q63 34 60 50C82 42 91 18 99 11Q106 31 94 56'))
  .replace('cx="38" cy="32"',pick('cx="38" cy="32"','cx="34" cy="22"','cx="29" cy="47"'))
  .replace('cx="115" cy="25"',pick('cx="115" cy="25"','cx="112" cy="34"','cx="66" cy="15"'))
// The state catalog shares terminal forms, e.g. all spent fuels use ash.
const sheet={}
const variants={}
function row(name,states){
  sheet[name]={}
  for(const [label,ref] of Object.entries(states)){
    if (Object.hasOwn(art,ref)) sheet[name][label]=ref
    else {
      if(!ref.startsWith('<')) throw Error('Unknown sprite '+ref)
      const key=name+'-'+label
      variants[key]=ref
      sheet[name][label]='states/'+key
    }
  }
}
const coals=path('ff7120','M16 89L42 79L66 93L34 87ZM71 128L79 95L84 116L92 110L83 128ZM90 36L100 57L128 63L99 65Z')+dot('ffd55a',79,113,4)
// Preserve the orientation of the hot seams as they recede into basalt.
const basalt=tile('cooled',(d,g,base,edge)=>fissures(d,edge)+change(
  path(g,'M3 46L36 60L53 24L42 66L3 57ZM71 51L92 6L81 49L103 52ZM68 96L105 79L138 69L111 82L77 99L88 135Z')+
  path('95867b','M4 5H44L22 12L9 31ZM104 47L138 18V34ZM5 124L25 115L34 139L19 129ZM98 107L117 92L138 96L119 100Z')))
const fracture=change(path('322e35','M97 4L62 57L77 66L42 107L50 109L27 140L65 104L56 102L92 64L73 55L103 4ZM70 54L116 44L140 54L118 37L75 46ZM60 94L33 84L4 93L32 76L67 86Z'))
const boiling=tile('water',waves)+
  pick([[37,73,10],[85,93,15],[108,56,7],[62,49,5],[53,112,6]],[[42,98,14],[56,65,8],[118,80,6],[98,49,5],[88,88,9]],[[75,52,7],[46,79,14],[26,107,5],[84,111,5],[108,87,11]]).map(([x,y,r])=>
  `<circle cx="${x}" cy="${y}" r="${r}" fill="none" stroke="#f8f8fc" stroke-width="4"/>`).join('')+
  path('ffb448','M3 132Q34 107 72 124T141 113V141H3Z')
const drips=group(pick('translate(0 0)','translate(128 8) scale(-.86 .9)','translate(26 15) scale(.78 .92)'),path('d96b1a','M72 36C72 57 43 78 43 99A29 29 0 0 0 101 99C101 75 72 57 72 36Z')+
  path('ffd26d','M72 64Q64 79 53 94A20 20 0 1 0 92 99Q90 89 72 64Z')+
  line('fff7d9',6,'M64 94L60 102')+dot('ed8821',69,17,7)+dot('fab335',95,39,5))+pick('',dot('ed8821',92,19,4),dot('ed8821',51,19,7))
const dried={406149:'79502d',769747:'c8833d','3b5f45':'805034','b2c672':'f7bf61','9dbd72':'eab463','8d5529':'643821',d96133:'c58a4c'}
const recolor=(body,palette)=>body.replace(/#([a-f0-9]{6})/gi,(_,key)=>'#'+(palette[key]||key))

const {burning,frozen,freezing,thawing}=thermal({index,pick,path,dot,group,change,tile,grain,bands,art,recolor})
row('wood',{
  intact:'wood',frozen:frozen.wood,burning:burning.wood,
  charred:tile('charcoal',grain)+coals,ash:'ash',empty:'air'
})
row('glass',{
  solid:'glass',frozen:frozen.glass,cracked:art.glass+fracture,
  melting:'mglass',falling:drips,shards:'shards',empty:'air'
})
row('water',{full:'water',freezing:freezing(false),frozen:'ice',boiling,steam:'steam',empty:'air'})
row('lava',{
  molten:'lava',cooling:tile('cooling',fissures)+path('67392b','M3 3H110L89 39L50 42L38 60L3 44Z'),
  cooled:basalt,cracked:basalt+fracture.replace('322e35','ebe4cf'),rubble:'rubble'
})
row('iron',{intact:'iron',frozen:frozen.iron,heated:tile('hot',boss)+coals.replace('ff7120','ffe06c'),
  rusted:'rust',scrap:'scrap',flakes:'flakes'})
row('stone',{intact:'stone',frozen:frozen.stone,heated:tile('cooling',strata)+coals,
  cracked:art.stone+fracture,rubble:'rubble',dust:'dust'})
row('chalk',{intact:'chalk',wet:tile('stone',chalk)+at(55,58,.56,art.wet),cracked:art.chalk+fracture,dust:'dust'})
row('murky',{full:'murky',freezing:freezing(true),frozen:tile('murky',flake),steam:'steam',sediment:'sand'})
row('ice',{solid:'ice',cracked:art.ice+fracture,thawing,water:'water',steam:'steam'})
row('sand',{loose:'sand',wet:recolor(art.sand,{d79c4d:'956c44',f4c568:'be8850'})+at(69,13,.48,art.wet),molten:'mglass',glass:'glass'})
for(const name of ['branch','flowers','fern','moss','rope']){
  const base=art[name]
  const dry=recolor(base,dried)
  const charred=base.replace(/#[0-9a-f]{6}/gi,hex=>parseInt(hex.slice(1,3),16)<128?'#433a37':'#71635f')
  row(name,{
    intact:name,frozen:frozen[name],...(name==='rope'?{}:{dry}),
    burning:burning[name],
    charred:charred+dot('fc8b16',pick(72,75,66),105,4)+dot('de4f11',pick(58,83,60),90,3),ash:'ash',empty:'air'
  })
}
row('rod',{intact:'rod',frozen:frozen.rod,
  heated:recolor(art.rod,{'343944':'a73910','8d9ca5':'ffbc3d','434e58':'d94811','9ea9ae':'ffde68'}),
  rusted:recolor(art.rod,{'343944':'5b3221','8d9ca5':'bb602c','434e58':'803f25','9ea9ae':'e69a4e',dbe2d6:'e68145'}),scrap:'scrap'})
row('wisp',{nib:'wisp',chilled:recolor(art.wisp,{f73808:'488cad',df4904:'4272a6',ff9e13:'8acde0',ffe4a7:'d9fbff',fd9215:'6db6d7'}),
  charged:art.wisp+star(20,55,.71,'ffb41e')+star(123,119,.8,'ed7015')+star(54,13,.54,'e56b0a'),ember:'ember'})
row('fire',{lit:'fire',fading:at(23,144*(1-.66),.66,art.fire),smoke:'smoke',ash:'ash',empty:'air'})
const prefix=pick('','variants/b/','variants/c/')
const files={...art,...Object.fromEntries(Object.entries(variants).map(([key,value])=>['states/'+key,value]))}
for (const [key,body] of Object.entries(files)){
  if(index && key==='air')continue
  const stem=prefix+(key.startsWith('states/')?'states/':'')
  const name=key.split('/').at(-1)
  mkdirSync(stem+'svg',{recursive:true})
  mkdirSync(stem+'png',{recursive:true})
  const source=svg(name,body)
  write(stem+'svg/'+name+'.svg',source)
  const ref=prefix+key
  ;(editions[key]??=[]).push(ref)
  sources[ref]='data:image/svg+xml;base64,'+Buffer.from(source).toString('base64')
}
Object.assign(families,sheet)
}
for(let i=0;i<3;i++)makeSet(i)
write('states.json',JSON.stringify(families,null,2)+'\n')
write('editions.json',JSON.stringify(editions,null,2)+'\n')
write('preview.html',read('viewer.html.in').replace('/* SHEET */',()=>JSON.stringify(families)).replace('/* ART */',()=>JSON.stringify(sources)).replace('/* EDITIONS */',()=>JSON.stringify(editions)))
console.log(Object.keys(sources).length,'drawings including empty')
