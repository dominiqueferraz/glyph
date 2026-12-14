// These three studies only change how existing actions are presented.
const compositions=['veins','orrery','hand']
const design=()=>document.documentElement.dataset.deck
const dialSun='<svg class="seal" viewBox="-40 -40 80 80" aria-hidden="true">'+
  Array.from({length:16},(_,i)=>'<path fill="#eeb359" transform="rotate('+22.5*i+')" d="M-3 -27L0 -'+(i%2?34:40)+'L3 -27Z"/>').join('')+
  '<circle r="25" fill="#ffbd53"/><circle r="21.5" stroke="#b56720" fill="none" stroke-width="1.4"/></svg>'
seals.veins=dialSun
seals.orrery=dialSun
seals.hand='<svg class="seal" viewBox="0 0 64 80" aria-hidden="true"><path fill="#df5626" d="M33 1Q58 20 49 37Q57 35 59 26C75 79 32 82 17 73Q-10 60 8 31L15 42C14 26 39 22 33 1Z"/><path fill="#ffb12d" d="M36 21C54 44 64 70 31 75Q3 67 15 44L21 53Q18 43 36 21Z"/><path fill="#ffde7d" d="M35 37Q62 72 31 73Q8 67 35 37Z"/></svg>'

const dialArt='<svg class="orrery" aria-hidden="true" viewBox="-195 -139 390 139" preserveAspectRatio="none">'+
  '<path fill="#292a50" d="M-195 0V-64Q-150 -64 -113 -89A177 177 0 0 1 113 -89Q150 -64 195 -64V0Z"/>'+
  '<path fill="#393965" d="M-137 0A137 137 0 0 1 137 0Z"/>'+
  '<g stroke="#dcb46d" fill="none"><path d="M-195 -64Q-150 -64 -113 -89A177 177 0 0 1 113 -89Q150 -64 195 -64"/>'+
  '<path d="M-130 0A130 130 0 0 1 130 0M-124 0A124 124 0 0 1 124 0M-98 0A98 98 0 0 1 98 0M-74 0A74 74 0 0 1 74 0"/>'+
  Array.from({length:41},(_,j)=>'<path transform="rotate('+(j*4.5-90)+')" d="M0 -124V-'+(j%5?119:113)+'"/>').join('')+
  '</g><g fill="#fff3af">'+[[-146,-58],[-123,-36],[-65,-98],[65,-98],[123,-36],[146,-58],[-58,-28],[58,-28]].map(([x,y])=>'<path transform="translate('+x+' '+y+')" d="M0 -7L1 -1L5 0L1 1L0 7L-1 1L-5 0L-1 -1Z"/>').join('')+
  '</g></svg>'
const scenes={
  draw:'<circle cx="40" cy="27" r="20" fill="#ffcf6b"/><path fill="#af3820" d="M0 38L24 6L51 31L69 19L80 32V56H0Z"/><path fill="#ffab32" d="M23 6L16 24L24 20L32 37L29 19L37 22Z"/><path fill="#592835" d="M0 30L33 44L80 26V56H0Z"/><path d="M26 45Q40 39 66 48T80 46V56H0V43Z" fill="#e7682a"/>',
  liquid:'<circle fill="#fff4bc" cx="59" cy="13" r="9"/><path fill="#31808e" d="M0 22C33 34 47 -7 56 19C27 12 49 41 80 20V56H0Z"/><path fill="#f4f2c1" d="M0 20C31 31 54 -12 58 22Q46 12 39 24L41 16Q18 34 0 26Z"/><path fill="#244263" d="M0 30C29 12 42 59 80 26V56H0Z"/><path fill="#78cbd0" d="M0 41Q19 34 39 44T80 38V44Q65 57 38 48T0 46Z"/>',
  glass:'<path fill="#567465" d="M0 46L18 18L30 33L43 1L58 32L67 19L80 46V56H0Z"/><path fill="#fff9d2" d="M8 40L18 18L16 37ZM28 46L43 1L43 29ZM55 43L67 19V37Z"/><path fill="#223c3c" d="M0 36L37 50L80 32V56H0Z"/><path fill="#fff" d="M62 1L64 8L70 10L64 12L62 20L60 12L54 10L60 8Z"/>',
  focus:'<circle cx="40" cy="17" r="15" fill="#ffea94"/><path fill="#8e4023" d="M0 50L22 3L43 48L64 12L80 40V56H0Z"/><path fill="#4c2623" d="M0 48L9 24L23 46L39 11L59 51L68 25L80 49V56H0Z"/>',
  none:''
}
function instrument(){
  const footer=document.querySelector('footer')
  footer.insertAdjacentHTML('afterbegin',dialArt+'<div class="needle" aria-hidden="true"></div>')
}
function dressSlot(k,i){
  const wood=k==='share'?'focus':k
  return '<span aria-hidden="true" class="number">'+['I','II','III'][i]+'</span>'+
    '<svg class="landscape" aria-hidden="true" viewBox="0 0 80 56" preserveAspectRatio="none">'+scenes[wood]+'</svg>'
}
// Each socket is beside one material. Reserve it for the first occurrence
// of its glyph. Extra copies and empty slots use spare sockets without a line.
const sockets=[
  {key:'draw', x:135,y:772, path:'L135 848L211 879V1103', end:'211 1103'},
  {key:'liquid', x:437,y:785, path:'L540 793V1360', end:'540 1360'},
  {key:'glass', x:172,y:407, path:'H451', end:'451 407'}
]
const timber={x:119,y:434,path:'H235',end:'235 434'}
let mounts=[]
function arrange(){
  const board=$('scene').firstElementChild
  if(!board||!board.getScreenCTM())return
  const matrix=board.getScreenCTM(),footer=document.querySelector('footer')
  const buttons=[...document.querySelectorAll('.slot')]
  const calc=(x,y)=>[x*matrix.a+matrix.e,y*matrix.d+matrix.f]
  const width=innerWidth
  const dial=Math.min(width/390,1.15)
  footer.style.setProperty('--dial',dial+'px')
  const sun=calc(room?614:470,180)
  const play=$('primary')
  play.style.setProperty('--sun-x',sun[0]+'px')
  play.style.setProperty('--sun-y',Math.max(sun[1],$('scene').getBoundingClientRect().top+play.offsetHeight/2+1)+'px')
  buttons.forEach((node,i)=>{
    const [x,y]=calc(mounts[i].x,mounts[i].y)
    node.style.setProperty('--pin-x',x+'px')
    node.style.setProperty('--pin-y',y+'px')
  })
  const [cx,cy]=calc(...(room?[293,790]:[749,913]))
  footer.style.setProperty('--signal-x',cx+'px')
  footer.style.setProperty('--signal-y',cy+'px')
  footer.style.setProperty('--signal-width',Math.min(width*.48,(width-cx)*2-12)+'px')
}
function adorn(){
  const board=$('scene').firstElementChild
  const spare=sockets.filter(s=>!run.includes(s.key))
  mounts=run.map((key,i)=>!room?timber:
    key==='none'||run.indexOf(key)!==i?spare.shift():sockets.find(s=>s.key===key))
  board.insertAdjacentHTML('beforeend','<g id="veins" fill="none" pointer-events="none">'+mounts.map(({x,y,path,end},i)=>
    run[i]==='none'||run.indexOf(run[i])!==i?'<g class="vein"/>':
    '<g class="vein"><path d="M'+x+' '+y+path+'" stroke="currentColor" stroke-width="5" stroke-dasharray="5 10" stroke-linecap="round"/><path d="M-11 0L0 -11L11 0L0 11Z" fill="currentColor" transform="translate('+end+')"/></g>').join('')+'</g>')
  board.querySelector('circle[fill="#ffa11b"]').parentNode.classList.add('outlet')
}
function markCast(){
  const skin=design()
  if(!compositions.includes(skin))return
  const footer=document.querySelector('footer')
  const next=run.findIndex((_,i)=>$('slots').children[i].classList.contains('next'))
  const index=active===-1?Math.max(0,next):active
  footer.style.setProperty('--angle',(run.length===1?0:(index-1)*57)+'deg')
  footer.classList.toggle('casting',active!==-1)
  footer.classList.toggle('idle',mode==='ready')
  footer.style.setProperty('--card',run.length===1?0:active-1)
  if(skin==='veins'){
    document.querySelectorAll('.vein').forEach((g,i)=>g.classList.toggle('lit',active===i))
  }
}
