
<template>
  <div class="sakura-container">
    <canvas ref="canvas"></canvas>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'

const canvas = ref(null)

// let frameId = null
let startTime = 0

let frameId = null
let timeoutId = null

onMounted(() => {
  const el = canvas.value
  const ctx = el.getContext('2d')

  const SIZE = 1080
  const FPS = 30
  const DURATION = 14

  el.width = SIZE
  el.height = SIZE

  // Seeded random generator
  let seed = 49

  function random() {
    seed = (seed + 0x6D2B79F5) | 0
    let x = seed
    x = Math.imul(x ^ (x >>> 15), x | 1)
    x ^= x + Math.imul(x ^ (x >>> 7), x | 61)
    return ((x ^ (x >>> 14)) >>> 0) / 4294967296
  }

  function rand(min, max) {
    return min + random() * (max - min)
  }

  function gaussian() {
    let u = 0
    let v = 0

    while (!u) u = random()
    while (!v) v = random()

    return Math.sqrt(-2 * Math.log(u)) *
        Math.cos(2 * Math.PI * v)
  }

  const SEGS = []
  const BLOOMS = []
  const FALL = []

  const PINK = '#ffcee0'
  const DEEP = '#ec76a0'
  const BARK = '#422822'

  // Background
  function createBackground() {
    const bg = document.createElement('canvas')
    bg.width = SIZE
    bg.height = SIZE

    const bctx = bg.getContext('2d')

    const gradient = bctx.createLinearGradient(0, 0, 0, SIZE)

    gradient.addColorStop(0, 'rgb(24,30,62)')
    gradient.addColorStop(1, 'rgb(84,52,88)')

    bctx.fillStyle = gradient
    bctx.fillRect(0, 0, SIZE, SIZE)

    // Soft background light spots
    for (let i = 0; i < 22; i++) {
      const x = rand(0, SIZE)
      const y = rand(0, SIZE)
      const r = rand(16, 52)

      bctx.beginPath()
      bctx.arc(x, y, r, 0, Math.PI * 2)
      bctx.fillStyle = 'rgba(120,79,110,0.65)'
      bctx.fill()
    }

    // Blur background
    const blurred = document.createElement('canvas')
    blurred.width = SIZE
    blurred.height = SIZE

    const blctx = blurred.getContext('2d')
    blctx.filter = 'blur(12px)'
    blctx.drawImage(bg, 0, 0)

    return blurred
  }

  const background = createBackground()

  // Recursive tree generation
  function grow(x, y, a, L, w, d) {
    const x2 = x + L * Math.cos(a)
    const y2 = y - L * Math.sin(a)

    SEGS.push({ x, y, x2, y2, w, d })

    if (d >= 4 && random() < 0.8) {
      BLOOMS.push({
        x: x2,
        y: y2,
        d,
        a: rand(0, Math.PI * 2)
      })
    }

    if (d === 7) return

    for (const s of [-1, 1]) {
      if (d < 2 || random() < 0.85) {
        const a2 = a + s * rand(0.25, 0.65)

        grow(
            x2,
            y2,
            a2,
            L * 0.78,
            w * 0.72,
            d + 1
        )
      }
    }
  }

  // Generate tree
  grow(330, 1090, 1.3, 215, 30, 0)

  // Falling petals
  for (let i = 0; i < 60; i++) {
    FALL.push({
      u: random(),
      v: random(),
      w: random()
    })
  }

  // Draw a single petal
  function petal(x, y, angle, r) {
    const points = []

    for (let j = 0; j < 25; j++) {
      const s = -1 + (j / 24) * 2

      let f = r * 0.5 + 0.5 * Math.sqrt(1 - s * s)
      f -= r * 0.16 * Math.exp(-Math.pow(s / 0.2, 2))

      const q = s * r * 0.45

      const px = f * Math.cos(angle) - q * Math.sin(angle)
      const py = f * Math.sin(angle) + q * Math.cos(angle)

      points.push([x + px, y + py])
    }

    ctx.beginPath()
    ctx.moveTo(x, y)

    for (const [px, py] of points) {
      ctx.lineTo(px, py)
    }

    ctx.closePath()
  }

  // Draw a flower
  function bloom(x, y, angle, openness) {
    const r = 48 * (0.2 + 0.8 * openness)

    for (let k = 0; k < 5; k++) {
      const a = angle + k * Math.PI * 2 / 5

      petal(x, y, a, r)
      ctx.fillStyle = PINK
      ctx.fill()

      petal(x, y, a, r * 0.45)
      ctx.fillStyle = DEEP
      ctx.fill()
    }

    // Flower center details
    for (let k = 0; k < 8; k++) {
      const a = angle + k * 0.8

      const ex = x + r * 0.4 * Math.cos(a)
      const ey = y + r * 0.4 * Math.sin(a)

      ctx.beginPath()
      ctx.moveTo(x, y)
      ctx.lineTo(ex, ey)
      ctx.strokeStyle = '#7850d7'
      ctx.lineWidth = 1
      ctx.stroke()

      ctx.beginPath()
      ctx.arc(ex, ey, 2, 0, Math.PI * 2)
      ctx.fillStyle = '#f5cd46'
      ctx.fill()
    }
  }

  function clamp(value, min, max) {
    return Math.max(min, Math.min(max, value))
  }

  // Draw tree branches
  function drawBranches(t) {
    ctx.lineCap = 'round'

    for (const seg of SEGS) {
      const { x, y, x2, y2, w, d } = seg

      const g = clamp((t - d * 0.6) / 0.7, 0, 1)

      if (g <= 0) continue

      const ex = x + (x2 - x) * g
      const ey = y + (y2 - y) * g

      ctx.strokeStyle = BARK
      ctx.lineWidth = w + 1

      ctx.beginPath()
      ctx.moveTo(x, y)
      ctx.lineTo(ex, ey)
      ctx.stroke()

      ctx.beginPath()
      ctx.arc(ex, ey, w / 2 + 1, 0, Math.PI * 2)
      ctx.fillStyle = BARK
      ctx.fill()
    }
  }

  // Draw blossoms
  function drawBlooms(t) {
    for (const b of BLOOMS) {
      const { x, y, d, a } = b

      let o = (t - 2.5 - d * 0.5 - a / 2.1) / 1.6
      o = clamp(o, 0, 1)

      if (o > 0) {
        bloom(x, y, a, 1 - Math.pow(1 - o, 3))
      }
    }
  }

  // Draw falling petals
  function drawFalling(t) {
    for (let i = 0; i < FALL.length; i++) {
      const { u, v, w } = FALL[i]

      const dt = t - 4 - v * 9

      if (dt <= 0) continue

      const x = u * SIZE + 40 * Math.sin(dt * 1.7 + i)
      const y = -30 + (70 + w * 90) * dt

      petal(x, y, i + dt * 2.2, 24)

      ctx.fillStyle = PINK
      ctx.fill()
    }
  }

  // Main rendering function
  function render(t) {
    ctx.clearRect(0, 0, SIZE, SIZE)
    ctx.drawImage(background, 0, 0)

    // Draw shadow behind tree
    ctx.save()
    ctx.translate(10, 14)
    ctx.shadowColor = 'rgba(0,0,0,0.45)'
    ctx.shadowBlur = 18

    drawBranches(t)
    drawBlooms(t)

    ctx.restore()

    // Draw foreground
    drawBranches(t)
    drawBlooms(t)
    drawFalling(t)

    // Final warm center glow
    if (t > 2) {
      ctx.save()
      ctx.shadowColor = '#fff3c4'
      ctx.shadowBlur = 35

      ctx.beginPath()
      ctx.arc(330, 1090, 13, 0, Math.PI * 2)
      ctx.fillStyle = '#fff3c4'
      ctx.fill()

      ctx.restore()
    }
  }

  // 30 FPS animation
  function animate(timestamp) {
    if (!startTime) startTime = timestamp

    const elapsed = (timestamp - startTime) / 1000
    const t = Math.min(elapsed, DURATION)

    render(t)

    if (t < DURATION) {
      timeoutId = setTimeout(() => {
        frameId = requestAnimationFrame(animate)
      }, 1000 / FPS)
    }
  }

  animate(performance.now())
})

onUnmounted(() => {
  cancelAnimationFrame(frameId)
  clearTimeout(timeoutId)
})
</script>

<style scoped>
.sakura-container {
  width: 100%;
  max-width: 800px;
  aspect-ratio: 1;
  margin: 0 auto;
  overflow: hidden;
  background: #181e3e;
}

canvas {
  display: block;
  width: 100%;
  height: 100%;
}
</style>
