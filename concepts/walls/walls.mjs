// Nib and the Living Script wall study. One surface opening and one connected, hole-free cavern.
// # is solid, L is buried lava. All other cells belong to the playable cutout.
export const layouts = {
  tutorial: [
    '#BBB#',
    '#...#',
    '...##',
    '...##',
    '...##',
    '#...#',
    '#....',
    '##P.#'
  ],
  siphon: [
    '###GG#',
    '##....',
    '####..',
    '####.#',
    '...#.#',
    'PV.#.#',
    '##.#.#',
    'LLWWW#'
  ]
}
function randomFor(seed) {
  let state = seed >>> 0
  return () => {
    state = (state + 0x6d2b79f5) >>> 0
    let z = Math.imul(state ^ state >>> 15, state | 1)
    z ^= z + Math.imul(z ^ z >>> 7, z | 61)
    return ((z ^ z >>> 14) >>> 0) / 4294967296
  }
}

function contour(map, random) {
  const edges = new Map()
  const open = (x,y) => map[y]?.[x] && !'#L'.includes(map[y][x])
  const key = (x,y) => x + ',' + y
  const ox = 470 - 72 * map[0].length
  let left, right
  for (const [y,row] of map.entries()) for (let x=0; x<row.length; x++) {
    if (!open(x,y)) continue
    if (y===0) {
      if (left === undefined) left = x
      right = x+1
    }
    // Walk the exposed edges, with playable space on the right of the screen at the start.
    for (const [a,b,dx,dy] of [[0,0,0,1],[0,1,1,0],[1,1,0,-1],[1,0,-1,0]]) {
      if (open(x-dy,y+dx) || (y===0 && dx===-1)) continue
      const locked = !'.P'.includes(row[x]) || (row[x]==='P' && dx===1 && row.includes('V'))
      const k=key(x+a,y+b)
      if (edges.has(k)) throw Error('Ambiguous diagonal join at '+k)
      edges.set(k, {dx,dy,locked})
    }
  }
  let x=left,y=0,prev=null
  const points=[]
  while (true) {
    const k=key(x,y), next=edges.get(k)
    let px=ox+144*x, py=370+144*y
    // Keep the face in the rock's half-cell. Two opposing faces cannot meet.
    const fixed = !prev || !next || prev.locked || next.locked
    let bevel=0
    if (!fixed) {
      const bend = prev.dx*next.dy-prev.dy*next.dx
      const span = bend>0 ? 17 : 51
      const a = 10+Math.floor(random()*span)
      const b = bend ? 10+Math.floor(random()*span) : 0
      if (bend>0) bevel = 35+Math.floor(random()*45)
      px = Math.max(12,Math.min(928,px-a*prev.dy-b*next.dy))
      py += a*prev.dx+b*next.dx
    }
    points.push([px,py,fixed,bevel])
    if (!next) break
    edges.delete(k)
    x+=next.dx; y+=next.dy; prev=next
  }
  if (edges.size || x!==right || y!==0) throw Error('Expected one connected cave with one mouth')
  // Carve across the rock corners, keeping the endpoints of material edges fixed.
  const facets=points.flatMap(([u,v,fixed,bevel],i)=>{
    if (!bevel) return [[u,v,fixed]]
    return [points[i-1],points[i+1]].map(([a,b])=>{
      const t=Math.min(.73,bevel/Math.hypot(a-u,b-v))
      return [Math.round(u+(a-u)*t),Math.round(v+(b-v)*t),false]
    })
  })
  return {points:facets,ox,left:ox+144*left,right:ox+144*right}
}

function wallPath(points) {
  const toward=([x,y],[u,v],dist)=>{
    const f=Math.min(.32,dist/Math.hypot(u-x,v-y))
    return Math.round(x+(u-x)*f)+' '+Math.round(y+(v-y)*f)
  }
  return points.map(([x,y,locked],i)=>{
    if (locked) return 'L'+x+' '+y
    const a=toward(points[i],points[i-1],21)
    const b=toward(points[i],points[i+1],21)
    return 'L'+a+'Q'+x+' '+y+' '+b
  }).join('')
}

function tracery(ox) {
  let lines='',crossings=''
  for(let y=514;y<1600;y+=144)lines+='M0 '+y+'H940'
  for(let x=ox;x<940;x+=144) {
    lines+='M'+x+' 514V1600'
    // Let the lines curve around a small open diamond at each crossing.
    for(let y=658;y<1600;y+=144) {
      crossings+='M'+x+' '+(y-14)+'q0 14 14 14q-14 0 -14 14q0 -14 -14 -14q14 0 14 -14Z'
    }
  }
  return '<g stroke="#efdec7" stroke-width="1.4" stroke-linejoin="round">'+
    '<path fill="none" d="'+lines+'"/><path fill="#fdf1df" d="'+crossings+'"/></g>'
}

export function makeBoard(level, seed, sprites) {
  const map=layouts[level], rand=randomFor(seed)
  const {points,ox,left,right}=contour(map,rand)
  const int=(a,b)=>a+Math.floor(rand()*(b-a+1))
  const A=int(184,307),B=int(176,309)
  const bank=[Math.round(left*.65),A+int(-39,29)]
  const rim=[Math.round(right+(940-right)*.4),B+int(0,52)]
  const ridge = 'M0 '+A+'L'+bank.join(' ')+wallPath(points)+
    'L'+rim.join(' ')+'L940 '+B+'V1672H0Z'
  const grass=(x,y,size)=>'<path fill="#1f1a19" transform="translate('+x+' '+y+') scale('+size+')" d="M0 0Q-12 -31 0 -55Q12 -31 0 0M-3 -1Q-22 -16 -27 -35Q-9 -28 -3 -1M4 -2Q11 -29 28 -34Q24 -16 4 -2"/>'
  const plants = [0.33,0.78].map((t,i)=>grass(Math.round(t*bank[0]),Math.round(A*(1-t)+t*bank[1])+1,i?1:.65)+
    grass(Math.round(940*(1-t)+t*rim[0]),Math.round(B*(1-t)+t*rim[1])+1,i?.7:1)).join('')
  let seams='',cells='',details=''
  for(let y=433;y<1590;y+=int(225,384)) {
    seams+='M0 '+y+'C230 '+(y+int(-155,155))+' 720 '+(y+int(-140,140))+' 940 '+(y+int(-65,65))
  }
  const names={G:'glass',P:'wisp',V:'vent',L:'lava',W:'water',B:'wood'}
  const counts={wood:0,glass:0,lava:0,water:0}
  for(const [j,row] of map.entries())for(const [i,v] of [...row].entries()){
    const name=names[v]
    if(!name)continue
    const x=ox+i*144,y=370+j*144
    if(v==='V')details+='<path transform="translate('+x+' '+(y+144)+')" d="M72 0L61 52L82 69L55 113L72 144M61 52L23 28M82 69L106 37" fill="none" stroke="#ef7116" stroke-width="5"/>'
    const order=v==='B'?['-b','','-c']:['','-b','-c']
    const suffix=name in counts?order[counts[name]++%3]:''
    cells+='<g data-material="'+name+'" data-col="'+i+'" data-row="'+j+'" transform="translate('+x+' '+y+')"><rect width="144" height="144" fill="none" pointer-events="all"/><use href="#sprite-'+name+suffix+'"/></g>'
  }
  return '<svg xmlns="http://www.w3.org/2000/svg" width="940" height="1672" viewBox="0 0 940 1672">'+
    '<title>Nib and the Living Script · '+level+' · Seed '+seed+'</title><defs>'+sprites+'<clipPath id="rock"><path d="'+ridge+'"/></clipPath></defs>'+
    '<rect width="940" height="1672" fill="#fdf1df"/><circle cx="'+(left+right)/2+'" cy="180" r="40" fill="#ffa11b"/>'+
    tracery(ox)+'<path fill="#1f1a19" d="'+ridge+'"/>'+
    '<path fill="none" clip-path="url(#rock)" stroke="#fdf1df" stroke-width="3" d="'+seams+'"/>'+plants+details+cells+'</svg>'
}
