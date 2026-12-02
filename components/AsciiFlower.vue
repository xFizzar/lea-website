<script setup>
import { onMounted, onBeforeUnmount, ref } from 'vue'

const screen = ref(null)
const FPS = 24
const MESSAGE = 'for you ♥'
const HEART_COLORS = ['#d85c91', '#e879ad', '#f3a5c8', '#f6c6dc']
const PETALS = ['#fff8f1', '#f3a4c6', '#d84c70', '#a88bd6', '#f6d65c', '#f49a45']
const GREENS = ['#315f45', '#477b50', '#6f9c61', '#8bad72']
const GOLD = ['#a66c20', '#d59b36', '#f0c45b']
const SHADE = ' .:-=+*#%@'
let frame = 0
let raf = 0
let start = 0
let last = 0
let cols = 72
let rows = 30
let hearts = []
let scene = []

const rand = (a, b) => a + Math.random() * (b - a)
const norm = v => { const m = Math.hypot(...v) || 1; return v.map(x => x / m) }
const cross = (a, b) => [a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]]
const add = (p, d, k) => p.map((v, i) => v + d[i] * k)

function buildScene() {
  const points = [], flowers = []
  const neck = [0, -.12, 0], center = [0, .12, 0], golden = Math.PI * (3 - Math.sqrt(5))
  const heads = []
  for (let i = 0; i < 10; i++) {
    const el = (88 - 60 * Math.sqrt(i / 9)) * Math.PI / 180, az = i * golden
    const d = [Math.cos(el)*Math.cos(az), Math.sin(el), Math.cos(el)*Math.sin(az)]
    heads.push([add(center, d, .64 * rand(.92, 1.05)), norm(d)])
  }
  let disc = 0
  heads.forEach(([pos, axis], idx) => {
    const base = add(pos, axis, -.03)
    for (let j = 0; j < 42; j++) {
      const t = j / 41, p = base.map((v, i) => v + (neck[i] - v) * t)
      points.push({ p, n: axis, palette: GREENS, tone: -.15, ch: null })
    }
    if (idx === 3 || idx === 8) {
      flowers.push({ p: pos, kind: 'tulip', color: PETALS[idx === 3 ? 2 : 1], R: .11, seed: rand(0, 6.28) })
    } else {
      flowers.push({ p: pos, kind: 'disc', color: PETALS[disc % PETALS.length], center: GOLD, petals: [13,8,6,7,12,9][disc % 6], R: rand(.12,.14), seed: rand(0,6.28) })
      disc++
    }
  })
  for (let i = 0; i < 8; i++) {
    const a = (i + .4) / 8 * Math.PI * 2, c = Math.cos(a), s = Math.sin(a)
    const base = [.26*c, .30, .26*s], d = norm([c,.15,s]), side = [-s,0,c], n = norm(cross(side,d))
    for (let ti = 0; ti < 25; ti++) for (let wi = -4; wi <= 4; wi++) {
      const t = ti/24, w = wi/4, curl = .025*w*w
      const p = [base[0]+d[0]*.30*t+side[0]*.07*Math.sin(Math.PI*t)*w+n[0]*curl,
        base[1]+d[1]*.30*t-.10*t*t+n[1]*curl,
        base[2]+d[2]*.30*t+side[2]*.07*Math.sin(Math.PI*t)*w+n[2]*curl]
      points.push({p,n,palette:GREENS,tone:wi===0?-.25:0})
    }
  }
  // Faceted paper wrap, stems and ribbon around the bouquet base.
  for (let i=0;i<38;i++) {
    const t=i/37, r=.06+.30*t, y=-.20+.50*t, count=Math.max(12,Math.floor(170*r))
    for(let j=0;j<count;j++){
      const a=j/count*Math.PI*2, fold=.3*(Math.abs(Math.sin(5*a))-.6)
      points.push({p:[r*Math.cos(a),y+.03*Math.sin(9*a),r*Math.sin(a)],n:norm([Math.cos(a),-.6,Math.sin(a)]),palette:['#9477a8','#c5a5c5','#ead4e4','#fff0e7'],tone:fold})
    }
  }
  for(let i=0;i<7;i++){
    const a=i/7*Math.PI*2
    for(let j=0;j<28;j++){const t=j/27;points.push({p:[.025*Math.cos(a)*(1+1.2*t),-.20-.30*t,.025*Math.sin(a)*(1+1.2*t)],n:[Math.cos(a),0,Math.sin(a)],palette:GREENS})}
  }
  for(let j=0;j<75;j++){
    const a=j/75*Math.PI*2
    points.push({p:[.24*Math.cos(a),-.12,.24*Math.sin(a)],n:[Math.cos(a),0,Math.sin(a)],palette:['#9e456d','#d86c99','#f1a9c5'],tone:0,ch:'='})
  }
  // Bow loops and tails.
  for(const side of [-1,1]){
    for(let j=0;j<55;j++){
      const a=j/55*Math.PI*2
      for(const f of [1,.7]) points.push({p:[side*(.07+.07*Math.cos(a))*f,.04*Math.sin(a)*f-.10,.26],n:[side*.3,.2,.93],palette:['#9e456d','#d86c99','#f1a9c5'],ch:'*'})
    }
    for(let j=0;j<24;j++){const t=j/23;points.push({p:[side*.06*t,-.12-.15*t,.275],n:[0,0,1],palette:['#9e456d','#d86c99','#f1a9c5'],ch:'+'})}
  }
  return {points, flowers,
    stars:Array.from({length:105},()=>{const a=rand(0,Math.PI*2), el=rand(.3,1.4),r=rand(.4,.95);return [r*Math.cos(a)*Math.cos(el),.12+r*Math.sin(el),r*Math.sin(a)*Math.cos(el),rand(0,6.28),rand(1.5,4)]})}
}
function project(p, angle, scale, cx, cy) {
  const ca=Math.cos(angle),sa=Math.sin(angle),ct=Math.cos(.30),st=Math.sin(.30)
  const xr=p[0]*ca-p[2]*sa, zr=p[0]*sa+p[2]*ca, yp=p[1]-.2
  const yt=yp*ct-zr*st, zt=yp*st+zr*ct, f=4/(4-zt)
  return [cx+xr*f*scale*2,cy-yt*f*scale,zt,f]
}
function render(t, dt) {
  const el=screen.value
  if(!el)return
  const rect=el.getBoundingClientRect(), cellW=8.5, cellH=16
  const newCols=Math.max(32,Math.floor(rect.width/cellW)), newRows=Math.max(18,Math.floor(rect.height/cellH))
  if(newCols!==cols||newRows!==rows){cols=newCols;rows=newRows}
  const chars=Array.from({length:rows},()=>Array(cols).fill(' '))
  const colors=Array.from({length:rows},()=>Array(cols).fill(''))
  const depth=Array.from({length:rows},()=>Array(cols).fill(-1e9))
  const viewRows=rows-2, scale=Math.max(1,Math.min((viewRows-2)/1.45,(cols-2)/2.7)),cx=cols/2,cy=1+.78*scale,angle=t*.6
  const plot=(x,y,z,ch,color)=>{x=Math.floor(x);y=Math.floor(y);if(y>=0&&y<viewRows&&x>=0&&x<cols&&z>depth[y][x]){depth[y][x]=z;chars[y][x]=ch;colors[y][x]=color}}
  hearts.forEach(h=>plot(((h.x+.015*Math.sin(t*1.2+h.phase))*cols)%cols,h.y*viewRows,-50,'♥',h.color))
  scene.points.forEach(o=>{
    const [x,y,z]=o.p,[col,row,zt]=project(o.p,angle,scale,cx,cy),[nx,ny,nz]=o.n
    const ca=Math.cos(angle),sa=Math.sin(angle),ct=Math.cos(.30),st=Math.sin(.30)
    const nxr=nx*ca-nz*sa,nzr=nx*sa+nz*ca,nyt=ny*ct-nzr*st,nzt=ny*st+nzr*ct
    let b=.25+.75*Math.max(0,nxr*-.38+nyt*.51+nzt*.76)+(o.tone||0);b=Math.max(0,Math.min(.999,b))
    plot(col,row,zt,o.ch||SHADE[Math.floor(b*SHADE.length)],o.palette[Math.floor(b*o.palette.length)])
  })
  scene.flowers.forEach(flower=>{
    const [fx,fy,z,f]=project(flower.p,angle,scale,cx,cy),rx=flower.R*f*scale*2,ry=flower.R*f*scale
    for(let row=Math.floor(fy-ry)-1;row<=fy+ry+1;row++)for(let col=Math.floor(fx-rx)-1;col<=fx+rx+1;col++){
      const dx=(col+.5-fx)/rx,dy=(row+.5-fy)/ry
      if(flower.kind==='disc'){
        const s=Math.hypot(dx,dy);if(s>1)continue
        if(s<.3){plot(col,row,z+.06,'o',flower.center[Math.floor((.55-.35*dx-.35*dy)*flower.center.length)]);continue}
        const ph=Math.atan2(dy,dx),reach=.32+.68*Math.abs(Math.cos(flower.petals*(ph+flower.seed+angle*.7)/2))**.7
        if(s>reach)continue
      }else{
        const v=(1-dy)/2,hw=.62*Math.sin(Math.PI*.5*Math.min(1,v*1.5+.05))
        if(v<0||v>1||hw<=0||Math.abs(dx)>hw)continue
        const xn=dx/hw;if(v>.72+.28*Math.cos(1.5*Math.PI*xn)**2)continue
      }
      const b=Math.max(0,Math.min(.999,.65-.22*dx-.2*dy))
      plot(col,row,z+.035,PETALS.length?'+*#%'[Math.floor(b*4)]:'.',flower.color)
    }
  })
  scene.stars.forEach(([x,y,z,phase,speed])=>{
    const [col,row,zt]=project([x,y,z],angle,scale,cx,cy),tw=Math.sin(t*speed+phase)
    if(tw>0.85)plot(col,row,zt+.02,'*','#fff3b0')
    else if(tw>.4)plot(col,row,zt,'+','#f5c5df')
    else if(tw>0)plot(col,row,zt,'·','#eaa8cb')
  })
  const msgStart=Math.max(0,Math.floor((cols-MESSAGE.length)/2)),shift=Math.floor(t*6)
  ;[...MESSAGE].forEach((ch,i)=>{if(msgStart+i<cols){chars[rows-2][msgStart+i]=ch;colors[rows-2][msgStart+i]=['#d85c91','#e879ad','#f3a5c8','#f6c6dc'][(i+shift)%4]}})
  const hint='I love you <3',hs=Math.max(0,Math.floor((cols-hint.length)/2))
  ;[...hint].forEach((ch,i)=>{if(hs+i<cols){chars[rows-1][hs+i]=ch;colors[rows-1][hs+i]='#d9b8d0'}})
  el.innerHTML = chars.map((line, r) => {
    let html = ''
    let last = null
    line.forEach((ch, c) => {
      const color = colors[r][c] || ''
      if (color !== last) {
        if (last !== null) html += '</span>'
        html += `<span style="color:${color || 'transparent'}">`
        last = color
      }
      // keep spaces visible even when they have no color
      html += (ch === ' ' && !color) ? '&nbsp;' : ch
    })
    if (last !== null) html += '</span>'
    return html
  }).join('\n')
}
function tick(now){
  const t=(now-start)/1000,dt=Math.min(.1,(now-last)/1000||0);last=now
  hearts.forEach(h=>{h.y-=h.speed*dt;if(h.y<0){h.x=Math.random();h.y=1;h.color=HEART_COLORS[Math.floor(Math.random()*HEART_COLORS.length)]}})
  while(hearts.length<18)hearts.push({x:Math.random(),y:rand(0,1),speed:rand(.03,.08),phase:rand(0,6.28),color:HEART_COLORS[Math.floor(Math.random()*HEART_COLORS.length)]})
  render(t,dt);frame++;raf=requestAnimationFrame(tick)
}
onMounted(()=>{
  scene=buildScene();start=last=performance.now()
  raf=requestAnimationFrame(tick)
})
onBeforeUnmount(()=>cancelAnimationFrame(raf))
</script>

<template>
  <div class="ascii-bouquet">
    <pre ref="screen" aria-label="Animated ASCII bouquet with floating hearts"></pre>
  </div>
</template>

<style scoped>
.ascii-bouquet {
  width: 100%;
  min-height: 480px;
  height: min(78vh, 760px);
  display: grid;
  place-items: center;
  overflow: hidden;
  border-radius: 18px;
  background: radial-gradient(ellipse at 50% 42%, #302238 0%, #17131f 48%, #100e17 100%);
  box-shadow: inset 0 0 70px #08070d;
}
pre {
  width: 100%;
  height: 100%;
  box-sizing: border-box;
  margin: 0;
  padding: 18px 10px;
  overflow: hidden;
  white-space: pre;
  text-align: center;
  font-family: "Cascadia Code", "SFMono-Regular", Consolas, monospace;
  font-size: clamp(7px, 1.05vw, 13px);
  line-height: 1.08;
  font-weight: 600;
  text-shadow: 0 0 7px currentColor;
}
@media (max-width: 600px) {
  .ascii-bouquet { min-height: 390px; height: 65vh; }
  pre { font-size: 7px; padding-inline: 3px; }
}
</style>
