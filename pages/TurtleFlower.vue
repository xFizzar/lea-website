
<template>
  <div id="top-left">
    <NuxtLink to="/">Back to Homepage</NuxtLink>
  </div>
  <div class="flower-container">
    <canvas ref="canvas"></canvas>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'

const canvas = ref(null)

let animationId = null
let angle = 0


onMounted(() => {
  const el = canvas.value
  const ctx = el.getContext('2d')

  const size = 800
  const center = size / 2

  el.width = size
  el.height = size

  ctx.fillStyle = "black"
  ctx.fillRect(0, 0, size, size)

  function animate() {
    if (angle >= 360) return

    const i = angle

    // HSV rainbow color converted to HSL
    const hue = ((0.85 + i / 720) % 1) * 360

    ctx.strokeStyle = `hsl(${hue}, 90%, 50%)`
    ctx.lineWidth = 2

    // Calculate flower position
    const r = 220 * Math.sin((6 * i * Math.PI) / 180)

    const x = r * Math.cos((i * Math.PI) / 180)
    const y = r * Math.sin((i * Math.PI) / 180)

    // Draw circle
    ctx.beginPath()
    ctx.arc(
        center + x,
        center - y,
        2,
        0,
        Math.PI * 2
    )
    ctx.stroke()

    angle++

    animationId = setTimeout(() => {
      requestAnimationFrame(animate)
    }, 30)
  }

  animate()
})

onUnmounted(() => {
  clearTimeout(animationId)
})
</script>

<style scoped>
.flower-container {
  width: 100%;
  max-width: 800px;
  aspect-ratio: 1 / 1;
  margin: 0 auto;
  background: white;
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
