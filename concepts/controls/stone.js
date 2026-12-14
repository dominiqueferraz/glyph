// The same paper, basalt and sun as the two cutaway studies.
const studies=['etching','fault','horizon']
const edge='M0 4Q83 9 179 5T400 6'
const design=()=>document.documentElement.dataset.deck
for(const key of studies)seals[key]='<svg class="seal" aria-hidden="true" viewBox="-32 -32 64 64"><circle fill="#ffa11b" r="23"/></svg>'
const grass='<path d="M0 0Q-9 -19 0 -38Q9 -19 0 0M-2 0Q-17 -7 -19 -23Q-6 -17 -2 0M2 0Q7 -18 20 -24Q15 -8 2 0"/>'
const print=(cls,h,paths)=>'<svg class="print '+cls+'" aria-hidden="true" viewBox="0 0 400 '+h+'" preserveAspectRatio="none">'+paths+'</svg>'
function printMarks(){
  $('frame').insertAdjacentHTML('afterbegin',
    print('top-edge',72,'<path fill="#1f1a19" d="M0 0H400V61L311 66L119 61L0 69Z"/>'+
      '<path fill="none" stroke="#fdf1df" stroke-width="1.25" d="M0 10Q86 3 182 8T400 6M0 57C100 45 230 66 400 52"/>')+
    print('outline',61,'<path fill="none" stroke="#1f1a19" stroke-width="1.5" d="M8 3L169 1L391 4Q398 4 398 10L396 51Q396 58 389 58L269 56L64 60L8 58Q2 58 2 52L3 9Q3 3 8 3Z"/>')+
    print('headland',79,'<path fill="#1f1a19" d="M0 17L73 11L181 18L205 62L144 69L0 66Z"/>'+
      '<path fill="none" stroke="#fdf1df" stroke-width="1.3" d="M0 58Q32 51 110 57T202 56"/>'+
      '<g fill="#1f1a19" transform="translate(38 14) scale(.36)">'+grass+'</g><g fill="#1f1a19" transform="translate(141 16) scale(.29)">'+grass+'</g>'))
  document.querySelector('footer').insertAdjacentHTML('afterbegin',
    print('under',90,'<path fill="none" stroke="#fdf1df" stroke-width="1.25" d="'+edge+'M0 72Q115 82 201 75T400 78"/>')+
    print('basin',86,'<path d="M0 19L44 15L87 18L91 10Q92 8 96 8L298 5Q305 5 306 9L310 17L400 12V86H0Z" fill="#fdf1df"/>')+
    print('transfer',72,'<path d="M0 17L72 22L86 7L322 11L339 19L400 10V72H0Z" fill="#28788a"/>'+
    '<path d="M0 28Q45 23 78 29T161 28T245 30T325 29T400 27V72H0Z" fill="#235569"/>'+
    '<path d="M0 17L72 22L86 7L322 11L339 19L400 10V18L341 26L321 18L90 14L74 28L0 24Z" fill="#59acb5"/>'))
}
function stratum(key){
  const id={draw:'lava',liquid:'water',glass:'glass-b',focus:'wood',share:'wood-b'}[key]
  if(!id)return ''
  return '<svg class="mineral" aria-hidden="true" viewBox="0 0 144 144"><use href="#sprite-'+id+'"/></svg>'
}
function prepareSky(){
  const root=$('scene').firstElementChild
  const sun=root.querySelector('circle[fill="#ffa11b"]')
  sun.parentNode.classList.add('outlet')
  // Keep the original flat solar disk. Rays are reserved for feedback.
  sun.nextElementSibling.remove()
}
function placeMarks(){
  const scene=$('scene').getBoundingClientRect()
  const board=$('scene').firstElementChild
  if(!board||!board.getScreenCTM())return
  const m=board.getScreenCTM()
  const sunX=(room?614:470)*m.a+m.e
  const sunY=Math.max(scene.top+30,180*m.d+m.f)
  const footer=document.querySelector('footer')
  footer.style.setProperty('--sky-x',sunX+'px')
  footer.style.setProperty('--sky-top',(scene.top+29)+'px')
  footer.style.setProperty('--sky-y',sunY+'px')
  footer.style.setProperty('--sky-left',Math.max(3,(sunX-30-3*Math.max(48,innerWidth*.14))/2)+'px')
  footer.style.setProperty('--square',Math.min(65,Math.max(48,144*m.a))+'px')
}
function stoneCast(){
  const footer=document.querySelector('footer')
  footer.classList.toggle('ready',mode==='ready')
  footer.classList.toggle('cast',active>=0)
  const delta=$('event').querySelector('b')?.textContent||''
  for(const [i,node] of [...$('slots').children].entries()){
    const value=i===active?delta:''
    if(node.dataset.heat!==value)node.dataset.heat=value
  }
}
