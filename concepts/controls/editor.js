// Each room offers only its prepared readings. All edits stay in this draft.
let draft=null
const notation={
  focus:['Give heat','Flammable','Ahead'],
  share:['Give heat','Flammable','Share nearby'],
  draw:['Draw heat','Hot surface','Nearby'],
  liquid:['Give heat','Liquid','Ahead'],
  glass:['Give heat','Brittle solid','Ahead']
}
const readings={
  focus:'Pip heats the first flammable obstacle ahead until it ignites.',
  share:'Pip shares heat among flammable objects in reach until they ignite.',
  draw:'Pip draws heat from the nearest hot surface in reach.',
  liquid:'Pip heats the liquid blocking the way.',
  glass:'Pip heats the brittle solid blocking the way.',
  none:'Pip skips this space.'
}
let usingKeys=false
document.addEventListener('pointerdown',()=>{usingKeys=false},true)
document.addEventListener('keydown',()=>{usingKeys=true},true)
const layerNames=['Action','Target','Reach']
const choices=()=>room?['draw','liquid','glass']:['focus','share']
const pad=$('editor')
const isChanged=()=>draft.keys.some((k,i)=>k!==run[i])
const editLine=d=>'<svg class="rule" viewBox="0 0 400 12" preserveAspectRatio="none" aria-hidden="true"><path d="'+d+'" stroke="currentColor" stroke-width="1.25" fill="none"/></svg>'
const arrow='<svg class="point" aria-hidden="true" viewBox="0 0 16 16"><path d="M5 2L11 8L5 14" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg>'
function edit(i){
  draft={keys:run.slice(),slot:i,part:-1,origin:i}
  pause()
  // A draft describes a rule. Only playback shows the actual transfer.
  trace.replaceChildren()
  document.body.classList.add('editing')
  $('scene').inert=true
  for(const b of document.querySelectorAll('#frame .meter'))b.inert=true
  $('rooms').onclick=$('title').onclick=()=>finishEdit(false)
  for(const b of [$('rooms'),$('title')]){
    label(b,'Cancel edit and return to '+titles[room])
    b.removeAttribute('aria-haspopup')
  }
  pad.hidden=false
  pad.innerHTML='<div id="desk"><div id="engraving">'+
    '<div id="master" aria-hidden="true"></div>'+
    '<div id="layers"></div></div><div id="meaning" role="status" tabindex="-1"></div></div>'+
    '<div id="tools"></div><div id="draftbar">'+editLine(edge)+
    '<div id="draftActions"><button id="cancelEdit" aria-label="Cancel changes">'+icon('close')+'</button><div id="draftMarks" role="group" aria-label="Spell order"></div>'+
    '<button id="apply" aria-label="Confirm spell">'+seals.etching+icon('check','action')+'</button></div>'+
    editLine('M0 4Q115 12 201 6T400 7')+'</div>'
  $('cancelEdit').onclick=()=>finishEdit(false)
  $('apply').onclick=()=>finishEdit(true)
  updateEditor()
  $('meaning').focus({preventScroll:true})
}
function leaveEditor(){
  draft=null
  pad.hidden=true
  pad.innerHTML=''
  document.body.classList.remove('editing')
  $('scene').inert=false
  for(const b of document.querySelectorAll('#frame .meter'))b.inert=false
  $('rooms').onclick=$('title').onclick=rooms
  $('name').textContent=titles[room]
  label($('rooms'),'Back to rooms')
  label($('title'),titles[room]+'. Choose room')
  for(const b of [$('rooms'),$('title')])b.setAttribute('aria-haspopup','dialog')
}
function finishEdit(save){
  if(!draft)return
  const changed=save&&isChanged(),i=save?draft.slot:draft.origin
  if(changed)programs[room]=draft.keys.slice()
  leaveEditor()
  if(changed)reset()
  else{draw();controls()}
  if(usingKeys)$('slots').children[i]?.focus({preventScroll:true})
}
function moveGlyph(delta){
  const i=draft.slot,j=i+delta
  if(j<0||j>=draft.keys.length)return
  const k=draft.keys[i]
  draft.keys[i]=draft.keys[j]
  draft.keys[j]=k
  draft.slot=j
  draft.part=-1
  updateEditor('draft'+j)
}
function updateEditor(focus){
  const {slot,keys,part}=draft
  const key=keys[slot],choosing=part>=0
  $('meaning').textContent=choosing?layerNames[part]+'. '+readings[key]:readings[key]
  set($('master'),glyph(key))
  $('master').dataset.layer=part
  const layers=$('layers')
  const singlePart=(part===1&&key!=='draw')||(part===2&&!room)
  $('master').hidden=(choosing||key==='none')&&!singlePart
  if(choosing||key==='none'){
    // A target can be swapped independently for the two heating marks.
    // Where the other strokes must change too, offer the whole prepared sign.
    const options=choices().filter(k=>!(part===1&&key!=='draw'&&k==='draw'))
    layers.innerHTML=options.map(k=>{
      const content='<span>'+(singlePart?notation[k][part]:notation[k].join(' · '))+'</span>'
      return '<button id="choose'+k+'" aria-label="'+(singlePart?notation[k][part]:readings[k])+'" aria-pressed="'+(k===key)+'">'+
        glyph(k,singlePart?part:-1)+content+(k===key?icon('check','chosen'):'')+'</button>'
    }).join('')
    for(const k of options)$('choose'+k).onclick=()=>{
      draft.keys[slot]=k
      draft.part=-1
      updateEditor('part'+(part<0?1:part))
    }
  }else{
    layers.innerHTML=notation[key].map((name,j)=>{
      const change=choices().some(k=>notation[k][j]!==name)
      return '<button id="part'+j+'" aria-label="'+layerNames[j]+', '+name+'" '+(change?'':'disabled')+'>'+
        glyph(key,j)+'<span>'+name+'</span>'+(change?arrow:'')+'</button>'
    }).join('')
    for(let j=0;j<3;j++)$('part'+j).onclick=()=>{draft.part=j;updateEditor('choose'+key)}
  }
  $('tools').innerHTML=choosing?'<button id="back" title="Back" aria-label="Back">'+icon('back')+'</button>':
    (room?'<button id="earlier" aria-label="Move earlier" title="Move earlier" '+(slot===0?'disabled':'')+'>'+icon('back')+'</button>':'')+
    '<button id="clearMark" title="Clear slot" aria-label="Clear slot" '+(key==='none'?'disabled':'')+'><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 14L15 2L22 9L10 21H9ZM7 10L14 17M9 21H22" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg></button>'+
    (room?'<button id="later" aria-label="Move later" title="Move later" '+(slot===keys.length-1?'disabled':'')+'>'+icon('back')+'</button>':'')
  if(choosing)$('back').onclick=()=>{draft.part=-1;updateEditor('part'+part)}
  else{
    if(room){
      $('earlier').onclick=()=>moveGlyph(-1)
      $('later').onclick=()=>moveGlyph(1)
    }
    $('clearMark').onclick=()=>{draft.keys[slot]='none';draft.part=-1;updateEditor('draft'+slot)}
  }
  $('draftMarks').innerHTML=keys.map((k,i)=>'<button id="draft'+i+'" aria-pressed="'+(i===slot)+'" aria-label="Glyph '+(i+1)+'. '+readings[k]+'">'+glyph(k)+'</button>').join('')
  keys.forEach((k,i)=>$('draft'+i).onclick=()=>{draft.slot=i;draft.part=-1;updateEditor('draft'+i)})
  const restart=t>0&&isChanged()
  label($('apply'),restart?'Apply and restart preview':'Confirm spell')
  pad.classList.toggle('will-reset',restart)
  pad.classList.toggle('in-progress',t>0)
  if(usingKeys&&focus)($(focus)?.disabled?$('meaning'):$(focus))?.focus({preventScroll:true})
}
document.addEventListener('keydown',e=>{
  if(!draft||e.key!=='Escape')return
  if(draft.part>=0)$('back').click()
  else finishEdit(false)
})
