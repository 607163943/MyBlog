<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'

/* ------------------------------------------------------------------
 * 暗色主题星空背景：由 Butterfly 主题的 universe.js 改写而来，
 * 去掉内部 data-theme 判断与自调用，改为由组件生命周期启停。
 * ------------------------------------------------------------------ */

/** 普通星、巨型星、彗星的颜色（rgba 的 RGB 部分，与原脚本一致） */
const STAR_COLOR = '226,225,142'
const GIANT_COLOR = '180,184,240'
const COMET_COLOR = '226,225,224'
/** 粒子数量 = 视口宽度 × 密度（原脚本为 0.216） */
const DENSITY = 0.216
/** 基础速度系数（原脚本为 0.05） */
const SPEED = 0.05
/** 彗星尾迹段数 */
const COMET_TRAIL = 30
/** 视口变化后重算画布与粒子数量的防抖时长 */
const RESIZE_DELAY = 150

interface UniverseEnv {
  width: number
  height: number
  /** 与原脚本一致：启动 50ms 后才允许生成彗星 */
  cometsEnabled: boolean
  ctx: CanvasRenderingContext2D
}

function randomBetween(min: number, max: number): number {
  return Math.random() * (max - min) + min
}

/** 以 percent% 的概率返回 true（对应原脚本的 m(t)） */
function chance(percent: number): boolean {
  return Math.floor(1000 * Math.random()) + 1 < 10 * percent
}

/** 单个粒子：普通星 / 巨型星 / 彗星，运动与闪烁逻辑与原脚本一致 */
class Particle {
  giant = false
  comet = false
  x = 0
  y = 0
  radius = 0
  dx = 0
  dy = 0
  fadingIn = true
  /** null = 未进入淡出；true = 淡出中；false = 等待下一帧重置 */
  fadingOut: boolean | null = null
  opacity = 0
  opacityThreshold = 0
  opacityStep = 0

  constructor(private readonly env: UniverseEnv) {
    this.reset()
  }

  reset(): void {
    this.giant = chance(3)
    this.comet = !this.giant && this.env.cometsEnabled && chance(10)
    this.x = randomBetween(0, this.env.width - 10)
    this.y = randomBetween(0, this.env.height)
    this.radius = randomBetween(1.1, 2.6)
    this.dx =
      randomBetween(SPEED, 6 * SPEED) +
      (this.comet ? SPEED * randomBetween(50, 120) : 0) +
      2 * SPEED
    this.dy = -randomBetween(SPEED, 6 * SPEED) - (this.comet ? SPEED * randomBetween(50, 120) : 0)
    this.fadingIn = true
    this.fadingOut = null
    this.opacity = 0
    this.opacityThreshold = randomBetween(0.2, this.comet ? 0.6 : 1)
    this.opacityStep = randomBetween(0.0005, 0.002) + (this.comet ? 0.001 : 0)
  }

  fadeIn(): void {
    if (!this.fadingIn) return
    this.fadingIn = this.opacity <= this.opacityThreshold
    this.opacity += this.opacityStep
  }

  fadeOut(): void {
    if (!this.fadingOut) return
    this.fadingOut = !(this.opacity < 0)
    this.opacity -= this.opacityStep / 2
    if (this.x > this.env.width || this.y < 0) {
      this.fadingOut = false
      this.reset()
    }
  }

  move(): void {
    this.x += this.dx
    this.y += this.dy
    if (this.fadingOut === false) this.reset()
    if (this.x > this.env.width - this.env.width / 4 || this.y < 0) this.fadingOut = true
  }

  draw(): void {
    const { ctx } = this.env
    ctx.beginPath()

    if (this.giant) {
      ctx.fillStyle = `rgba(${GIANT_COLOR},${this.opacity})`
      ctx.arc(this.x, this.y, 2, 0, 2 * Math.PI, false)
    } else if (this.comet) {
      ctx.fillStyle = `rgba(${COMET_COLOR},${this.opacity})`
      ctx.arc(this.x, this.y, 1.5, 0, 2 * Math.PI, false)
      for (let index = 0; index < COMET_TRAIL; index++) {
        ctx.fillStyle = `rgba(${COMET_COLOR},${this.opacity - (this.opacity / 20) * index})`
        ctx.rect(this.x - (this.dx / 4) * index, this.y - (this.dy / 4) * index - 2, 2, 2)
        ctx.fill()
      }
    } else {
      ctx.fillStyle = `rgba(${STAR_COLOR},${this.opacity})`
      ctx.rect(this.x, this.y, this.radius, this.radius)
    }

    ctx.closePath()
    ctx.fill()
  }
}

/** 在指定 canvas 上启动粒子背景，返回清理函数（取消 RAF、移除监听并清空画布） */
function createUniverse(canvas: HTMLCanvasElement): () => void {
  const context = canvas.getContext('2d')
  if (!context) return () => {}

  const ctx: CanvasRenderingContext2D = context
  const env: UniverseEnv = {
    width: 0,
    height: 0,
    cometsEnabled: false,
    ctx,
  }
  const particles: Particle[] = []
  let frameId = 0
  let resizeTimer: number | undefined
  let destroyed = false

  function syncParticleCount(): void {
    const target = Math.round(DENSITY * env.width)
    while (particles.length < target) particles.push(new Particle(env))
    if (particles.length > target) particles.length = target
  }

  function resizeCanvas(): void {
    const dpr = window.devicePixelRatio || 1
    env.width = window.innerWidth
    env.height = window.innerHeight
    // 位图按设备像素比放大，绘制坐标仍使用 CSS 像素，避免高分屏发虚
    canvas.width = Math.round(env.width * dpr)
    canvas.height = Math.round(env.height * dpr)
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0)
    syncParticleCount()
  }

  function render(): void {
    ctx.clearRect(0, 0, env.width, env.height)
    for (const particle of particles) {
      particle.move()
      particle.fadeIn()
      particle.fadeOut()
      particle.draw()
    }
  }

  function tick(): void {
    if (destroyed) return
    render()
    frameId = window.requestAnimationFrame(tick)
  }

  function handleResize(): void {
    if (resizeTimer !== undefined) window.clearTimeout(resizeTimer)
    resizeTimer = window.setTimeout(resizeCanvas, RESIZE_DELAY)
  }

  resizeCanvas()
  // 与原脚本一致：启动 50ms 后才允许新粒子成为彗星
  const cometTimer = window.setTimeout(() => {
    env.cometsEnabled = true
  }, 50)
  window.addEventListener('resize', handleResize)
  render()
  frameId = window.requestAnimationFrame(tick)

  return () => {
    destroyed = true
    window.cancelAnimationFrame(frameId)
    if (resizeTimer !== undefined) window.clearTimeout(resizeTimer)
    window.clearTimeout(cometTimer)
    window.removeEventListener('resize', handleResize)
    ctx.clearRect(0, 0, env.width, env.height)
  }
}

const canvasRef = ref<HTMLCanvasElement | null>(null)
let destroyUniverse: (() => void) | undefined

onMounted(() => {
  const canvas = canvasRef.value
  if (!canvas) return
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return
  destroyUniverse = createUniverse(canvas)
})

onBeforeUnmount(() => {
  destroyUniverse?.()
  destroyUniverse = undefined
})
</script>

<template>
  <canvas ref="canvasRef" class="universe-canvas" aria-hidden="true" />
</template>

<style scoped>
/* 固定在视口底层的装饰背景：页面内容的层级由 App.vue 的 .app-shell 抬升 */
.universe-canvas {
  position: fixed;
  inset: 0;
  z-index: 0;
  display: block;
  width: 100%;
  height: 100%;
  pointer-events: none;
}

/* 系统开启“减少动态效果”时不启动动画，也不显示空白画布 */
@media (prefers-reduced-motion: reduce) {
  .universe-canvas {
    display: none;
  }
}
</style>
