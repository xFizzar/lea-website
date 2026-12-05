
<template>
  <div id="top-left">
    <NuxtLink to="/">Back to Homepage</NuxtLink>
  </div>
  <div class="galaxy-container">
    <canvas ref="canvas"></canvas>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'

const canvas = ref(null)

let animationId = null
let timeoutId = null


onMounted(async () => {
  const el = canvas.value
  const ctx = el.getContext('2d')

  const width = 780
  const height = 480
  const cx = width / 2
  const cy = height / 2

  el.width = width
  el.height = height

  // Reproducible random generator (seed 7)
  let seed = 7

  function random() {
    seed = (seed * 16807) % 2147483647
    return (seed - 1) / 2147483646
  }

  function rand(min, max) {
    return min + random() * (max - min)
  }

  function randInt(min, max) {
    return Math.floor(rand(min, max + 1))
  }

  // Gaussian random distribution
  function gaussian() {
    let u = 0
    let v = 0

    while (u === 0) u = random()
    while (v === 0) v = random()

    return Math.sqrt(-2 * Math.log(u)) *
        Math.cos(2 * Math.PI * v)
  }

  const tilt = 0.45
  const c = Math.cos(tilt)
  const s = Math.sin(tilt)

  function glow(h, v = 1) {
    const hue = ((h % 1) + 1) % 1 * 360
    return `hsl(${hue}, 70%, ${v * 50}%)`
  }

  function place(x, y) {
    y *= 0.55

    return {
      x: cx + x * c - y * s,
      y: cy - (x * s + y * c)
    }
  }

  function dot(x, y, size, color, blur = 0) {
    ctx.beginPath()
    ctx.fillStyle = color

    if (blur > 0) {
      ctx.shadowBlur = blur
      ctx.shadowColor = color
    }

    ctx.arc(x, y, size / 2, 0, Math.PI * 2)
    ctx.fill()

    ctx.shadowBlur = 0
  }

  // Background
  ctx.fillStyle = '#03030b'
  ctx.fillRect(0, 0, width, height)

  // Generate drawing particles
  const particles = []

  function addParticle(x, y, size, color, blur = 0) {
    particles.push({x, y, size, color, blur})
  }

  // Stars
  for (let i = 0; i < 140; i++) {
    addParticle(
        randInt(0, width),
        randInt(0, height),
        randInt(1, 3),
        'white'
    )
  }

  // Cosmic dust
  for (let i = 0; i < 700; i++) {
    const r = gaussian() * 120
    const a = rand(0, Math.PI * 2)

    const p = place(
        r * Math.cos(a),
        r * Math.sin(a)
    )

    addParticle(p.x, p.y, randInt(2, 4), glow(0.7, 0.3), 5)
  }

  // Four spiral arms
  for (let i = 0; i < 900; i++) {
    const d = i / 900

    for (let k = 0; k < 4; k++) {
      const a = k * Math.PI / 2 + d * 5.5
      const r = 10 + d * 290
      const spread = 4 + d * 26

      const x = r * Math.cos(a) + gaussian() * spread
      const y = r * Math.sin(a) + gaussian() * spread

      const p = place(x, y)

      const hue = 0.13 - d * 0.55
      const brightness = rand(0.6, 1)

      addParticle(
          p.x,
          p.y,
          randInt(2, 4),
          glow(hue, brightness),
          8
      )
    }
  }

  // Galaxy core
  for (let i = 0; i < 260; i++) {
    const r = gaussian() * 26
    const a = rand(0, Math.PI * 2)

    const p = place(
        r * Math.cos(a),
        r * Math.sin(a)
    )

    addParticle(
        p.x,
        p.y,
        randInt(2, 5),
        glow(0.12),
        10
    )
  }

  // White sparkles
  for (let i = 0; i < 40; i++) {
    const r = gaussian() * 150
    const a = rand(0, Math.PI * 2)

    const p = place(
        r * Math.cos(a),
        r * Math.sin(a)
    )

    addParticle(p.x, p.y, randInt(5, 8), 'white', 12)
  }

  // Bright central light
  addParticle(cx, cy, 26, '#fff3c4', 35)

  // Animate particle appearance
  let index = 0

  function animate() {
    const batchSize = 10

    for (
        let i = 0;
        i < batchSize && index < particles.length;
        i++, index++
    ) {
      const p = particles[index]

      dot(
          p.x,
          p.y,
          p.size,
          p.color,
          p.blur
      )
    }

    if (index < particles.length) {
      timeoutId = setTimeout(() => {
        animationId = requestAnimationFrame(animate)
      }, 12)
    }
  }

  animate()
})

onUnmounted(() => {
  cancelAnimationFrame(animationId)
  clearTimeout(timeoutId)
})
</script>

<style scoped>
.galaxy-container {
  width: 100%;
  max-width: 780px;
  aspect-ratio: 780 / 480;
  margin: 0 auto;
  background: #03030b;
  overflow: hidden;
}

canvas {
  display: block;
  width: 100%;
  height: 100%;
}

#top-left {
  position: absolute;
  top: 0;
  left: 0;
}
</style>
