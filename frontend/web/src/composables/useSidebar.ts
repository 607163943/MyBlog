import { computed, ref } from 'vue'

const STORAGE_KEY = 'myblog-sidebar-hidden'
/** 与 main.css 中的 --app-sidebar-collapse-duration 保持一致 */
const COLLAPSE_DURATION_MS = 400

function readStoredHidden(): boolean {
  try {
    return localStorage.getItem(STORAGE_KEY) === '1'
  } catch {
    return false
  }
}

/**
 * 侧栏显隐：给 <html> 切换 `sidebar-hidden` 类，全局收起各页面「主内容 + 侧栏」布局中的
 * 侧栏，并持久化到 localStorage；首屏恢复由 index.html 的内联脚本负责。
 */
const sidebarHidden = ref(readStoredHidden())

let animationTimer: number | undefined

/**
 * 宽屏下收拢 / 展开带过渡动画：动画期间给 <html> 加 `sidebar-animating`，
 * 由 CSS 临时裁剪侧栏溢出内容；平时不裁剪，保留卡片悬浮阴影。
 * 单栏布局与「减少动态效果」下没有动画，无需加类。
 */
function markAnimating() {
  if (!window.matchMedia('(min-width: 1025px)').matches) return
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return

  const root = document.documentElement
  root.classList.add('sidebar-animating')
  window.clearTimeout(animationTimer)
  animationTimer = window.setTimeout(() => {
    root.classList.remove('sidebar-animating')
  }, COLLAPSE_DURATION_MS)
}

function setSidebarHidden(hidden: boolean) {
  const changed = sidebarHidden.value !== hidden

  sidebarHidden.value = hidden
  document.documentElement.classList.toggle('sidebar-hidden', hidden)

  // 仅在真正切换时播放动画；首屏恢复状态不触发
  if (changed) {
    markAnimating()
  }

  try {
    localStorage.setItem(STORAGE_KEY, hidden ? '1' : '0')
  } catch {
    // 隐私模式等无法写入的场景下忽略，状态仅在本次会话内生效
  }
}

/** 侧栏是否显示：可直接用于开关类组件的 v-model */
const sidebarVisible = computed({
  get: () => !sidebarHidden.value,
  set: (value: boolean) => setSidebarHidden(!value),
})

function toggleSidebar() {
  setSidebarHidden(!sidebarHidden.value)
}

// 组件挂载前先同步一次，避免导入后状态与页面类名不一致
setSidebarHidden(sidebarHidden.value)

export function useSidebar() {
  return { sidebarHidden, sidebarVisible, setSidebarHidden, toggleSidebar }
}
