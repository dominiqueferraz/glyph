import {makeBoard,layouts} from './walls.mjs'
import assert from 'node:assert/strict'

// Flatten quadratic joins, then check the actual SVG cutout against the cell map.
function boundary(svg){
  const path=svg.match(/<clipPath id="rock"><path d="([^"]+)"/)[1]
  const points=[]
  for(const [,op,args] of path.matchAll(/([MLQ])([0-9 ]+)/g)){
    const [x,y,u,v]=args.split(' ').map(Number)
    if(op==='Q'){
      const [a,b]=points.at(-1)
      for(let i=1;i<=8;i++){
        const t=i/8,s=1-t
        points.push([s*s*a+2*t*s*x+t*t*u,s*s*b+2*t*s*y+t*t*v])
      }
    }else points.push([x,y])
  }
  return points
}
function inside(points,x,y){
  let odd=false
  for(let k=1;k<points.length;k++){
    const [a,b]=points[k-1], [c,d]=points[k]
    if((b>y)!==(d>y) && x<a+(c-a)*(y-b)/(d-b)) odd=!odd
  }
  return odd
}
for(const [level,map] of Object.entries(layouts)){
  const ox=470-72*map[0].length
  const cells=svg=>svg.slice(svg.indexOf('<g data-material'))
  const baseline=cells(makeBoard(level,0,''))
  for(let seed=0;seed<1000;seed++){
    const svg=makeBoard(level,seed,'')
    assert.equal(makeBoard(level,seed,''),svg)
    assert.equal(cells(svg),baseline)
    const points=boundary(svg)
    for(const [j,row] of map.entries())for(const [i,tile] of [...row].entries()){
      const open=!'#L'.includes(tile)
      const probes=tile==='#' ? [72] : [0.5,72,143.5]
      for(const dx of probes)for(const dy of probes){
        const x=ox+144*i+dx,y=370+144*j+dy
        if(inside(points,x,y)!==open)throw Error([level,seed,i,j,tile,x,y].join(' '))
      }
    }
  }
  console.log(level,'1000 seeds passed')
}
