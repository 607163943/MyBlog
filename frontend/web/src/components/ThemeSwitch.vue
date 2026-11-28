<script setup lang="ts">
import { useTheme } from '@/composables/useTheme'

const { isDark } = useTheme()
</script>

<template>
  <el-switch
    v-model="isDark"
    class="theme-switch"
    aria-label="切换亮色 / 暗色主题"
    title="亮色 / 暗色主题"
  >
    <template #inactive-action>
      <i class="ri-sun-fill" aria-hidden="true" />
    </template>
    <template #active-action>
      <i class="ri-moon-fill" aria-hidden="true" />
    </template>
  </el-switch>
</template>

<style scoped>
/* 主题开关外观对齐设计截图：
 * 亮色 = 浅灰轨道 + 白色圆钮 + 太阳图标；暗色 = 深灰轨道 + 深色圆钮 + 月亮图标
 * 颜色取自截图：轨道 #F2F2F2 / #2C2C2C，描边 #DCDFE6 / #4C4D4F，
 * 圆钮 #FFFFFF / #141414，图标 #606266 / #CFD3DC
 */
.theme-switch {
  --el-switch-off-color: #f2f2f2;
  --el-switch-on-color: #2c2c2c;
  --el-switch-border-color: #dcdfe6;

  flex-shrink: 0;
}

.theme-switch :deep(.el-switch__core) {
  min-width: 60px;
  height: 30px;
  border-radius: 15px;
}

.theme-switch :deep(.el-switch__core .el-switch__action) {
  left: 3px;
  width: 22px;
  height: 22px;
  color: #606266;
}

.theme-switch.is-checked :deep(.el-switch__core .el-switch__action) {
  left: calc(100% - 25px);
  color: #cfd3dc;
}

.theme-switch :deep(.el-switch__action i) {
  font-size: 13px;
  line-height: 1;
}

/* 键盘聚焦：使用主色描边，避免与轨道同色而看不见 */
.theme-switch :deep(.el-switch__input:focus-visible ~ .el-switch__core) {
  outline-color: var(--el-color-primary);
}

/* 暗色主题：深色轨道描边 + 深色圆钮（与页面底色一致） */
html.dark .theme-switch {
  --el-switch-border-color: #4c4d4f;
}

html.dark .theme-switch :deep(.el-switch__core .el-switch__action) {
  background-color: #141414;
}
</style>
