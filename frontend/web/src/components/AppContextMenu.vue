<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'

import { useSidebar } from '@/composables/useSidebar'
import { useTheme } from '@/composables/useTheme'

/** 菜单与视口边缘的最小间距 */
const EDGE_MARGIN = 8

const route = useRoute()
const router = useRouter()
const { isDark } = useTheme()
const { sidebarHidden, toggleSidebar } = useSidebar()

const menuRef = ref<HTMLElement>()
const visible = ref(false)
const position = ref({ x: 0, y: 0 })

// 浏览器前进 / 后退是否可用：Vue Router 会把可回退、可前进的位置写进 history.state
const canGoBack = ref(false)
const canGoForward = ref(false)

const themeLabel = computed(() => (isDark.value ? '日间模式' : '夜间模式'))
const themeIcon = computed(() => (isDark.value ? 'ri-sun-line' : 'ri-moon-line'))
const sidebarLabel = computed(() => (sidebarHidden.value ? '显示侧栏' : '隐藏侧栏'))
const sidebarIcon = computed(() => (sidebarHidden.value ? 'ri-side-bar-fill' : 'ri-side-bar-line'))

function syncHistoryAvailability() {
  const state = window.history.state as { back?: string | null; forward?: string | null } | null
  canGoBack.value = Boolean(state?.back)
  canGoForward.value = Boolean(state?.forward)
}

function close() {
  visible.value = false
}

/** 在给定坐标弹出菜单，越界时翻转到鼠标另一侧，并收敛到视口内 */
async function showAt(clientX: number, clientY: number) {
  visible.value = true
  position.value = { x: clientX, y: clientY }

  // 等浮层渲染出真实尺寸后再校正位置，这一步与首次绘制同在微任务内，不会闪动
  await nextTick()

  const menu = menuRef.value
  if (!menu) return

  // 用布局尺寸而非 getBoundingClientRect：入场缩放动画会缩小可视尺寸，导致边界判断偏小；
  // 视口尺寸取 clientWidth / clientHeight，排除滚动条占位，避免菜单压到滚动条上
  const width = menu.offsetWidth
  const height = menu.offsetHeight
  const maxX = document.documentElement.clientWidth - width - EDGE_MARGIN
  const maxY = document.documentElement.clientHeight - height - EDGE_MARGIN

  let x = clientX
  let y = clientY
  if (x > maxX) x = clientX - width
  if (y > maxY) y = clientY - height

  position.value = {
    x: Math.max(EDGE_MARGIN, Math.min(x, maxX)),
    y: Math.max(EDGE_MARGIN, Math.min(y, maxY)),
  }

  menu.focus({ preventScroll: true })
}

/** 输入框、可编辑区保留浏览器原生菜单，避免右键粘贴 / 输入法操作被拦截 */
function isEditableTarget(target: EventTarget | null): boolean {
  if (!(target instanceof Element)) return false
  return Boolean(
    target.closest('input, textarea, select, [contenteditable]:not([contenteditable="false"])'),
  )
}

/** 有选中文字时保留原生菜单，保证“复制所选内容”可用 */
function hasTextSelection(): boolean {
  const selection = window.getSelection()
  return Boolean(selection && !selection.isCollapsed && selection.toString().trim())
}

function handleContextMenu(event: MouseEvent) {
  // 按住 Shift 右键始终呼出浏览器原生菜单
  if (event.shiftKey || isEditableTarget(event.target) || hasTextSelection()) return

  event.preventDefault()

  const target = event.target instanceof Element ? event.target : null
  const rect = target?.getBoundingClientRect()
  // 键盘菜单键触发的 contextmenu 没有鼠标坐标，改为在目标元素中部弹出
  const isKeyboard = event.clientX === 0 && event.clientY === 0 && event.detail === 0
  const x = isKeyboard && rect ? rect.left + rect.width / 2 : event.clientX
  const y = isKeyboard && rect ? rect.top + rect.height / 2 : event.clientY

  void showAt(x, y)
}

function handlePointerDown(event: PointerEvent) {
  if (!visible.value) return
  const target = event.target
  if (menuRef.value && target instanceof Node && menuRef.value.contains(target)) return
  close()
}

function handleDocumentKeydown(event: KeyboardEvent) {
  if (!visible.value || event.key !== 'Escape') return
  event.preventDefault()
  close()
}

function handleMenuKeydown(event: KeyboardEvent) {
  if (event.key !== 'ArrowDown' && event.key !== 'ArrowUp') return

  const buttons = Array.from(
    menuRef.value?.querySelectorAll<HTMLButtonElement>('button:not(:disabled)') ?? [],
  )
  if (buttons.length === 0) return

  event.preventDefault()
  const current = buttons.indexOf(document.activeElement as HTMLButtonElement)
  const step = event.key === 'ArrowDown' ? 1 : -1
  const next =
    current === -1
      ? step > 0
        ? 0
        : buttons.length - 1
      : (current + step + buttons.length) % buttons.length

  buttons[next]?.focus()
}

function goBack() {
  close()
  router.back()
}

function goForward() {
  close()
  router.forward()
}

function reloadPage() {
  close()
  window.location.reload()
}

function goHome() {
  close()
  if (route.name === 'home') {
    const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches
    window.scrollTo({ top: 0, behavior: reduceMotion ? 'auto' : 'smooth' })
    return
  }
  void router.push({ name: 'home' })
}

// 主题与侧栏是站点开关，切换后保持菜单打开，方便连续调整并直接预览两种主题
function toggleTheme() {
  isDark.value = !isDark.value
}

watch(
  () => route.fullPath,
  () => {
    close()
    syncHistoryAvailability()
  },
  { immediate: true },
)

onMounted(() => {
  document.addEventListener('contextmenu', handleContextMenu)
  document.addEventListener('pointerdown', handlePointerDown, true)
  document.addEventListener('keydown', handleDocumentKeydown)
  // 捕获阶段监听滚动，页面内任意滚动容器滚动时都能关闭菜单
  window.addEventListener('scroll', close, true)
  window.addEventListener('resize', close)
  window.addEventListener('blur', close)
})

onBeforeUnmount(() => {
  document.removeEventListener('contextmenu', handleContextMenu)
  document.removeEventListener('pointerdown', handlePointerDown, true)
  document.removeEventListener('keydown', handleDocumentKeydown)
  window.removeEventListener('scroll', close, true)
  window.removeEventListener('resize', close)
  window.removeEventListener('blur', close)
})
</script>

<template>
  <Teleport to="body">
    <Transition name="context-menu">
      <div
        v-if="visible"
        ref="menuRef"
        class="context-menu"
        role="menu"
        aria-label="站点快捷菜单"
        tabindex="-1"
        :style="{ left: `${position.x}px`, top: `${position.y}px` }"
        @contextmenu.stop.prevent
        @keydown="handleMenuKeydown"
      >
        <div class="context-menu-toolbar" role="group" aria-label="页面导航">
          <button
            class="context-tool"
            type="button"
            title="返回"
            aria-label="返回上一页"
            :disabled="!canGoBack"
            @click="goBack"
          >
            <i class="ri-arrow-left-line" aria-hidden="true" />
          </button>
          <button
            class="context-tool"
            type="button"
            title="重新加载"
            aria-label="重新加载页面"
            @click="reloadPage"
          >
            <!-- 刷新图标按设计截图改为实心三角箭头的环形箭头（Material refresh） -->
            <svg class="context-tool-icon" viewBox="0 0 24 24" aria-hidden="true">
              <path
                fill="currentColor"
                d="M17.65 6.35A7.958 7.958 0 0 0 12 4c-4.42 0-7.99 3.58-7.99 8s3.57 8 7.99 8c3.73 0 6.84-2.55 7.73-6h-2.08A5.99 5.99 0 0 1 12 18c-3.31 0-6-2.69-6-6s2.69-6 6-6c1.66 0 3.14.69 4.22 1.78L13 11h7V4l-2.35 2.35z"
              />
            </svg>
          </button>
          <button
            class="context-tool"
            type="button"
            title="前进"
            aria-label="前进到下一页"
            :disabled="!canGoForward"
            @click="goForward"
          >
            <i class="ri-arrow-right-line" aria-hidden="true" />
          </button>
          <button
            class="context-tool"
            type="button"
            title="回到首页"
            aria-label="回到首页"
            @click="goHome"
          >
            <i class="ri-home-4-line" aria-hidden="true" />
          </button>
        </div>

        <div class="context-menu-list">
          <button class="context-item" type="button" role="menuitem" @click="toggleTheme">
            <i :class="themeIcon" aria-hidden="true" />
            <span>{{ themeLabel }}</span>
          </button>
          <button class="context-item" type="button" role="menuitem" @click="toggleSidebar">
            <i :class="sidebarIcon" aria-hidden="true" />
            <span>{{ sidebarLabel }}</span>
          </button>
        </div>
      </div>
    </Transition>
  </Teleport>
</template>

<style scoped>
/* 外观沿用站点卡片：同一圆角、描边与底色变量，亮 / 暗主题随 html.dark 切换 */
.context-menu {
  position: fixed;
  z-index: 3000;
  width: 232px;
  padding: 8px;
  border: 1px solid var(--el-border-color-light);
  border-radius: var(--app-card-radius);
  background-color: var(--app-card-bg);
  box-shadow:
    0 12px 32px rgba(31, 45, 61, 0.16),
    0 2px 8px rgba(31, 45, 61, 0.06);
  color: var(--el-text-color-regular);
  outline: none;
  transform-origin: top left;
  user-select: none;
  transition:
    background-color 0.4s ease,
    border-color 0.4s ease,
    box-shadow 0.4s ease;
}

html.dark .context-menu {
  border-color: rgba(255, 255, 255, 0.08);
  box-shadow:
    0 18px 40px rgba(0, 0, 0, 0.6),
    0 0 0 1px rgba(47, 170, 225, 0.16),
    0 0 20px rgba(47, 170, 225, 0.08);
}

.context-menu-toolbar {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 2px;
  padding-bottom: 6px;
  border-bottom: 1px dashed var(--el-border-color-light);
}

.context-tool {
  display: inline-flex;
  height: 40px;
  align-items: center;
  justify-content: center;
  border: none;
  border-radius: 10px;
  background-color: transparent;
  color: var(--el-text-color-regular);
  font-size: 20px;
  line-height: 1;
  cursor: pointer;
  transition:
    color 0.2s ease,
    background-color 0.2s ease,
    opacity 0.2s ease;
}

.context-tool:hover:not(:disabled) {
  background-color: var(--el-color-primary-light-9);
  color: var(--el-color-primary);
}

/* 刷新按钮的 SVG 图标：与其他按钮的 remixicon 字号保持一致（20px） */
.context-tool-icon {
  width: 20px;
  height: 20px;
  flex-shrink: 0;
}

.context-tool:active:not(:disabled) {
  color: var(--el-color-primary-light-3);
}

.context-tool:disabled {
  opacity: 0.35;
  cursor: default;
}

.context-menu-list {
  display: flex;
  flex-direction: column;
  gap: 2px;
  padding-top: 6px;
}

.context-item {
  display: flex;
  width: 100%;
  height: 40px;
  align-items: center;
  gap: 10px;
  padding: 0 10px;
  border: none;
  border-radius: 10px;
  background-color: transparent;
  color: var(--el-text-color-regular);
  font-size: 14px;
  font-weight: 500;
  text-align: left;
  cursor: pointer;
  transition:
    color 0.2s ease,
    background-color 0.2s ease;
}

.context-item i {
  flex-shrink: 0;
  color: var(--el-text-color-secondary);
  font-size: 18px;
  line-height: 1;
  transition: color 0.2s ease;
}

.context-item:hover {
  background-color: var(--el-color-primary-light-9);
  color: var(--el-color-primary);
}

.context-item:hover i {
  color: var(--el-color-primary);
}

.context-item:active {
  color: var(--el-color-primary-light-3);
}

.context-menu-enter-active,
.context-menu-leave-active {
  transition:
    opacity 0.16s ease,
    transform 0.16s ease;
}

.context-menu-enter-from,
.context-menu-leave-to {
  opacity: 0;
  transform: scale(0.96);
}

@media (prefers-reduced-motion: reduce) {
  .context-menu,
  .context-menu-enter-active,
  .context-menu-leave-active {
    transition: none;
  }
}
</style>
