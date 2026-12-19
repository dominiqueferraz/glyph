// All readouts observe the storyboard clock. The two rooms carry no cargo.
const sunSeal='<svg class="seal" aria-hidden="true" viewBox="0 0 72 72">'+
  '<path fill="#ffae30" d="M36 0L42 9L55 6L56 18L68 22L63 33L72 41L61 48L62 60L49 59L43 71L34 64L23 70L19 58L6 57L10 45L0 38L9 29L5 17L18 16L23 5L32 10Z"/>'+
  '<path d="M35 11Q55 12 60 33Q60 53 40 60Q20 62 12 42Q8 22 29 13" fill="none" stroke="#9d4b15" stroke-width="2"/>'+
  '<path d="M20 45Q14 32 25 24Q19 36 20 45" fill="#ffda75"/></svg>'
const seals={
  parchment:sunSeal,
  jade:'<svg class="seal" viewBox="0 0 72 72" aria-hidden="true"><circle cx="36" cy="36" r="29" fill="#ffb83c"/><g fill="none" stroke="#ffc866" stroke-width="2"><path d="M6 21A34 34 0 0 1 66 21M6 51A34 34 0 0 0 66 51"/></g><path fill="#fff1c7" d="M0 36L4 30L8 36L4 42ZM64 36L68 30L72 36L68 42Z"/></svg>',
  clay:'<svg class="seal" viewBox="0 0 72 72" aria-hidden="true"><path fill="#ffe3ab" d="M36 0L72 36L36 72L0 36Z"/><path fill="none" stroke="#a74020" stroke-width="2" d="M32 11L7 36L32 61M40 11L65 36L40 61"/><path fill="#a74020" d="M36 4L39 9L36 14L33 9ZM36 58L39 63L36 68L33 63Z"/></svg>'
}
const mini=(key)=>'<svg class="piece" aria-hidden="true" viewBox="0 0 144 144"><use href="#sprite-'+key+'"/></svg>'
// Only the marks are displayed. Use the same bands for the accessible reading.
const pace=value=>value<.005?0:value<.45?1:value<.9?2:3
const strengths=['Still','Gentle','Steady','Strong']
function wind(count){
  return '<svg viewBox="0 0 36 20" aria-hidden="true">'+
    [0,1,2].map(i=>'<path transform="translate('+(1+11*i)+' 1)" d="M0 0H5L12 9L5 18H0L7 9Z" fill="'+(i<count?'#ac4613':'#cebda3')+'"/>').join('')+'</svg>'
}
function pips(count){
  return '<svg viewBox="0 0 44 20" aria-hidden="true">'+[0,1,2].map(i=>
    '<circle cx="'+(7+15*i)+'" cy="10" r="5.4" fill="'+(i<count?'#237a91':'none')+'" stroke="#317388" stroke-width="2"/>').join('')+'</svg>'
}
function motion(clock){
  // Sample the same trajectory on either side of the frame in game seconds.
  const points=route[room],start=Math.max(0,clock-.05),end=Math.min(points.at(-1)[0],clock+.05)
  const [a,b]=position(points,start),[x,y]=position(points,end)
  const stopped=mode==='ready'||clock===0||clock<t||t>=endAt()
  const scale=stopped?0:1/(144*(end-start))
  const dx=(x-a)*scale,dy=(y-b)*scale,value=Math.hypot(dx,dy)
  const direction=value<.005?'Still':['Right','Down-right','Down','Down-left','Left','Up-left','Up','Up-right'][(Math.round(Math.atan2(dy,dx)*4/Math.PI)+8)%8]
  return {dx,dy,value,direction}
}
let snapshot
function readNib(clock,x,y){
  snapshot=motion(clock)
  const {value,direction}=snapshot
  set($('momentum'),wind(pace(value)))
  label($('momentum'),'Momentum · '+strengths[pace(value)]+(value?' · '+direction:''))
  set($('cargo'),pips(0))
  label($('cargo'),'Cargo empty. Preview carrying water')
  if(!value||matchMedia('(prefers-reduced-motion: reduce)').matches)return ''
  // Trail samples come from the path behind Nib, including through bends.
  let dots=''
  for(let n=1;n<=5;n++){
    const ago=clock-n*.135
    if(ago<0)break
    const [u,v]=position(route[room],ago)
    if(Math.hypot(x-u,y-v)<62)continue
    dots+='<circle cx="'+(u+Math.sin(n*2)*6)+'" cy="'+v+'" r="'+(10-n)+'" fill="#ed7510" opacity="'+(.97-.13*n)+'"/>'
  }
  return dots
}
const flow=(moving=false)=>'<svg aria-hidden="true" viewBox="0 0 52 18" class="pulse"><path d="M0 9H50M43 4L50 9L43 14" fill="none" stroke="#ca9d59" stroke-width="1.8"/>'+
  '<path d="M0 -5L6 0L0 5L-6 0Z" fill="#ffbd48" transform="translate('+(moving&&!matchMedia('(prefers-reduced-motion: reduce)').matches?8+33*((t*2.5)%1):24)+' 9)"/></svg>'
const pieces={focus:'wood',share:'wood-b',draw:'vent',liquid:'water',glass:'glass-b'}
function showCast(){
  let event=''
  const key=run[active]
  if(t===0&&mode==='ready'){
    if(!room)event=run[0]==='none'?'<i>No spell</i>':mini('wisp')+flow()+mini(pieces[run[0]])+(run[0]==='share'?mini('wood')+mini('wood-c'):'')
    else event=run.map(k=>({none:'—',draw:'Draw',liquid:'Boil',glass:'Melt'})[k]).join('  ·  ')
  }else if(key){
    const from=key==='draw'?'vent':'wisp',to=key==='draw'?'wisp':pieces[key]
    const moved={draw:heat-48,liquid:48+(run.includes('draw')?40:0)-heat,glass:39-heat,share:24-heat,focus:24-heat}[key]
    const verb={draw:'Drawing',liquid:'Boiling',glass:'Melting',share:'Sharing',focus:'Heating'}[key]
    const amount=Math.max(0,moved)
    const tally=amount?(key==='draw'?'+':'−')+amount:'0'
    event=mini(from)+flow(true)+mini(to)+(key==='share'?mini('wood')+mini('wood-c'):'')+'<i>'+verb+'</i><b>'+tally+'</b>'
  }else if(!room&&run[0]==='focus'&&t>=6.6&&t<7.65){
    event=mini('wood')+flow()+'<svg viewBox="0 0 144 144" aria-hidden="true">'+art[t<7.12?'wood-burning':'ash']+'</svg><i>'+(t<7.12?'Ignited':'Ash')+'</i>'
  }else if(room&&t>=8.6&&t<9.8){
    event=mini('water')+flow()+mini('wisp')+'<i>Cooling</i><b>−5</b>'
  }else{
    event='<i>'+(!room&&run[0]==='none'||room&&!run.includes('liquid')&&t>2.6?'No match':room&&t>1.95&&t<2.6?'Vent depleted':room&&t>=4.8&&t<8.6?'Crossing the pool':'Seeking the exit')+'</i>'
  }
  set($('event'),event)
}
function showCargo(){
  sheet('Carrying water','<p>Nib carries nothing here. Tap a load to preview it.</p><div id="loadFrame"></div><div id="loadSamples"></div>')
  const levels=['Empty','Light','Heavy','Full']
  $('loadSamples').innerHTML=levels.map((text,i)=>'<button class="sample" aria-label="Preview '+text.toLowerCase()+' load">'+pips(i)+text+'</button>').join('')
  function sample(index){
    const arc=index?'<circle cx="72" cy="72" r="67" pathLength="3" fill="none" stroke="#28788a" stroke-width="7" stroke-dasharray="'+index+' 3" transform="rotate(90 72 72)"/>':''
    $('loadFrame').innerHTML='<svg viewBox="-6 -6 156 156" aria-hidden="true"><use href="#sprite-wisp"/>'+arc+'</svg><div class="meter">'+pips(index)+'</div>'
    document.querySelectorAll('.sample').forEach((b,i)=>b.setAttribute('aria-pressed',String(index===i)))
  }
  document.querySelectorAll('.sample').forEach((b,i)=>b.onclick=()=>sample(i))
  sample(2)
}
