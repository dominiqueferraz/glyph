// Draw the ink once in chamber coordinates. A new frame, pause or resize
// must never move the pattern relative to the cavern.
document.documentElement.dataset.texture='grain'
const swatches=new Map()
function stoneInk(kind){
  if(swatches.has(kind))return swatches.get(kind)
  const canvas=document.createElement('canvas')
  const width=canvas.width=1500,height=canvas.height=1640
  const ctx=canvas.getContext('2d')
  let seed=27851
  const random=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296)
  const scatter=(range)=>(random()-.5)*range
  const polygon=(points,ink)=>{
    ctx.beginPath()
    for(const [x,y] of points)ctx.lineTo(x,y)
    ctx.closePath()
    ctx.fillStyle=ink
    ctx.fill()
  }
  // Warm carbon and paper share the same hue as the stone.
  const ink=(value)=>'rgba('+(value>0?'254,224,185,':'0,0,0,')+Math.abs(value)+')'
  if(kind==='slate'){
    // Adjacent broken faces, with no outlines or highlights along the joins.
    let prev
    for(let j=-2;j<24;j++){
      const row=[]
      for(let i=-1;i<13;i++){
        const x=i*148+scatter(100)+(j%2)*27
        row.push([x, j*94-.155*x+scatter(49)])
        const n=row.length-1
        if(!prev||!n)continue
        const value=scatter(1)
        polygon([prev[n-1],prev[n],row[n],row[n-1]],ink(value*(value>0 ? .058 : .36)))
      }
      prev=row
    }
  }
  if(kind==='flecks'){
    // Small groups of chipped, tapered marks with a little empty space between.
    for(let i=0;i<2700;i++){
      const x=random()*width,y=random()*height
      const amount=random()>.76?4:1
      for(let k=0;k<amount;k++){
        const size=1.3+random()**3*7.4
        ctx.save()
        ctx.translate(x+scatter(27),y+scatter(24))
        ctx.rotate(-.47+scatter(1.12))
        ctx.scale(size,size*(.3+random()*.56))
        polygon([[-.86,.1],[-.14,-.76],[.8,-.11],[.27,.66]],ink(random()>.55 ? .042+random()*.079 : -.33))
        ctx.restore()
      }
    }
  }
  // A very fine tooth keeps the planes and small chips in the same print.
  const strength=kind==='grain' ? 1 : kind==='flecks' ? .32 : .23
  const basalt=[31,26,25]
  const pixels=ctx.getImageData(0,0,width,height),data=pixels.data
  for(let y=0;y<height;y++){
    const fade=Math.min(1,Math.max(0,(1604-y)/68))
    for(let x=0;x<width;x++){
      const i=(y*width+x)*4
      const grain=(random()+random()-1)*strength
      const mix=data[i+3]/255
      for(let c=0;c<3;c++){
        const base=basalt[c]
        data[i+c]=base+(data[i+c]-base)*mix+grain*(c===2?16:19)
      }
      data[i+3]=255*fade*Math.min(1,x/112,(width-1-x)/112)
    }
  }
  ctx.putImageData(pixels,0,0)
  const url=canvas.toDataURL()
  swatches.set(kind,url)
  return url
}
function paintStone(board){
  const kind=document.documentElement.dataset.texture
  const contour=board.querySelector('path[clip-path="url(#rock)"]')
  const old=board.querySelector('#stone-ink')
  if(kind==='solid'){old?.remove();return}
  // Below the fissure, plants, cells and the moving wisp.
  if(!old)contour.insertAdjacentHTML('afterend','<image id="stone-ink" x="-280" y="0" width="1500" height="1640" clip-path="url(#rock)" pointer-events="none" aria-hidden="true"/>')
  board.querySelector('#stone-ink').setAttribute('href',stoneInk(kind))
}
window.addEventListener('message',e=>{
  const value=e.data?.texture
  if(e.source!==parent||!['grain','flecks','slate','solid'].includes(value))return
  document.documentElement.dataset.texture=value
  paintStone($('scene').firstElementChild)
})
