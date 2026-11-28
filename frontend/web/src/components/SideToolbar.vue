<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { Top } from '@element-plus/icons-vue'

import { useSidebar } from '@/composables/useSidebar'
import { useSideTools } from '@/composables/useSideTools'
import { useTheme } from '@/composables/useTheme'

const { isDark } = useTheme()
const { sidebarHidden, toggleSidebar } = useSidebar()
const { toolsExpanded, toggleTools } = useSideTools()

// 与原先的回到顶部一致：页面滚动后才出现整组工具
const visible = ref(false)

function updateVisible() {
  visible.value = window.scrollY > 0
}

function scrollToTop() {
  const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches
  window.scrollTo({ top: 0, behavior: reduceMotion ? 'auto' : 'smooth' })
}

function toggleTheme() {
  isDark.value = !isDark.value
}

onMounted(() => {
  updateVisible()
  window.addEventListener('scroll', updateVisible, { passive: true })
})

onBeforeUnmount(() => {
  window.removeEventListener('scroll', updateVisible)
})
</script>

<template>
  <Transition name="side-toolbar">
    <div
      v-show="visible"
      class="side-toolbar"
      role="toolbar"
      aria-label="页面工具"
      aria-orientation="vertical"
    >
      <!-- 主题与侧栏按钮成组显示 / 收起：收起向右滑出，展开从右侧滑回 -->
      <Transition name="side-tool-slide">
        <div v-if="toolsExpanded" class="side-tool-group">
          <button
            class="side-tool"
            type="button"
            :title="isDark ? '日间模式' : '夜间模式'"
            :aria-label="isDark ? '切换为日间模式' : '切换为夜间模式'"
            @click="toggleTheme"
          >
            <i :class="isDark ? 'ri-sun-fill' : 'ri-moon-fill'" aria-hidden="true" />
          </button>

          <button
            class="side-tool"
            type="button"
            :title="sidebarHidden ? '显示侧栏' : '隐藏侧栏'"
            :aria-label="sidebarHidden ? '显示侧栏' : '隐藏侧栏'"
            @click="toggleSidebar"
          >
            <i class="ri-arrow-left-right-fill" aria-hidden="true" />
          </button>
        </div>
      </Transition>

      <button
        class="side-tool"
        type="button"
        :title="toolsExpanded ? '收起工具' : '展开工具'"
        :aria-label="toolsExpanded ? '收起主题与侧栏按钮' : '展开主题与侧栏按钮'"
        :aria-expanded="toolsExpanded"
        @click="toggleTools"
      >
        <i class="ri-settings-3-fill" aria-hidden="true" />
      </button>

      <button
        class="side-tool"
        type="button"
        title="回到顶部"
        aria-label="回到顶部"
        @click="scrollToTop"
      >
        <el-icon :size="20"><Top /></el-icon>
      </button>
    </div>
  </Transition>
</template>

<style scoped>
/* 右下角竖排工具组：固定在回到顶部原来的位置，向上堆叠 */
.side-toolbar {
  position: fixed;
  right: var(--app-gutter);
  bottom: 32px;
  z-index: 90;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 12px;
}

/* 主题 + 侧栏按钮组：与工具组其余按钮保持同样的竖向间距 */
.side-tool-group {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 12px;
}

/* 收起：整组向右滑出并淡出；展开：从右侧滑回原位 */
.side-tool-slide-enter-active,
.side-tool-slide-leave-active {
  transition:
    opacity 0.25s ease,
    transform 0.25s ease;
}

.side-tool-slide-enter-from,
.side-tool-slide-leave-to {
  opacity: 0;
  transform: translateX(20px);
}

/* 中性工具按钮：沿用站点卡片底色、圆角与描边，随主题切换 */
.side-tool {
  display: inline-flex;
  width: 44px;
  height: 44px;
  align-items: center;
  justify-content: center;
  border: 1px solid var(--el-border-color-light);
  border-radius: 12px;
  background-color: var(--app-card-bg);
  box-shadow: var(--app-card-shadow);
  color: var(--el-text-color-regular);
  font-size: 20px;
  line-height: 1;
  cursor: pointer;
  transition:
    color 0.2s ease,
    border-color 0.2s ease,
    background-color 0.4s ease,
    box-shadow var(--app-card-hover-duration);
}

.side-tool:hover {
  border-color: var(--el-color-primary-light-5);
  color: var(--el-color-primary);
  box-shadow: var(--app-card-hover-shadow-soft);
}

.side-tool:active {
  color: var(--el-color-primary-light-3);
}

html.dark .side-tool {
  border-color: rgba(255, 255, 255, 0.08);
}

/* 出现 / 消失：淡入淡出 + 上移，与原先回到顶部的节奏一致 */
.side-toolbar-enter-active,
.side-toolbar-leave-active {
  transition:
    opacity 0.25s ease,
    transform 0.25s ease;
}

.side-toolbar-enter-from,
.side-toolbar-leave-to {
  opacity: 0;
  transform: translateY(12px);
}

@media (max-width: 768px) {
  .side-toolbar {
    right: 16px;
    bottom: 20px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .side-toolbar,
  .side-toolbar-enter-active,
  .side-toolbar-leave-active,
  .side-tool-slide-enter-active,
  .side-tool-slide-leave-active {
    transition: none;
  }
}
</style>
