<script setup lang="ts">
import { RouterView } from 'vue-router'

import AppContextMenu from '@/components/AppContextMenu.vue'
import AppFooter from '@/components/AppFooter.vue'
import AppHeader from '@/components/AppHeader.vue'
import SideToolbar from '@/components/SideToolbar.vue'
import UniverseBackground from '@/components/UniverseBackground.vue'
import { useTheme } from '@/composables/useTheme'

const { isDark } = useTheme()
</script>

<template>
  <!-- 星空背景只在暗色主题下挂载：亮色不创建画布，也不启动动画 -->
  <UniverseBackground v-if="isDark" />

  <div class="app-shell">
    <AppHeader />

    <main class="app-main">
      <RouterView v-slot="{ Component }">
        <Transition name="page-fade" mode="out-in">
          <component :is="Component" />
        </Transition>
      </RouterView>
    </main>

    <AppFooter />

    <SideToolbar />
    <AppContextMenu />
  </div>
</template>

<style scoped>
.app-shell {
  /* 抬升页面内容，压在 UniverseBackground 的固定画布之上 */
  position: relative;
  z-index: 1;
  display: flex;
  min-height: 100vh;
  flex-direction: column;
}

.app-main {
  flex: 1;
  padding: 28px var(--app-gutter) 56px;
}

.page-fade-enter-active,
.page-fade-leave-active {
  transition:
    opacity 0.18s ease,
    transform 0.18s ease;
}

.page-fade-enter-from {
  opacity: 0;
  transform: translateY(6px);
}

.page-fade-leave-to {
  opacity: 0;
}

@media (max-width: 768px) {
  .app-main {
    padding: 18px 16px 40px;
  }
}
</style>
