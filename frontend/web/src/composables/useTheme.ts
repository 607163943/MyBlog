import { computed, ref } from 'vue'

export type ThemeMode = 'light' | 'dark'

const STORAGE_KEY = 'myblog-theme'

function readStoredTheme(): ThemeMode {
  try {
    return localStorage.getItem(STORAGE_KEY) === 'dark' ? 'dark' : 'light'
  } catch {
    return 'light'
  }
}

const theme = ref<ThemeMode>(readStoredTheme())

/**
 * 应用主题：在 <html> 上切换 Element Plus 暗色主题所需的 `dark` 类，
 * 同时同步 color-scheme（滚动条、表单控件）并持久化到 localStorage。
 */
function setTheme(mode: ThemeMode) {
  theme.value = mode

  const root = document.documentElement
  root.classList.toggle('dark', mode === 'dark')
  root.style.colorScheme = mode

  try {
    localStorage.setItem(STORAGE_KEY, mode)
  } catch {
    // 隐私模式等无法写入的场景下忽略，主题仅在本次会话内生效
  }
}

/** 是否暗色主题：可直接用于 el-switch 的 v-model */
const isDark = computed({
  get: () => theme.value === 'dark',
  set: (value: boolean) => setTheme(value ? 'dark' : 'light'),
})

// 组件挂载前先同步一次；首屏防闪烁由 index.html 的内联脚本负责
setTheme(theme.value)

export function useTheme() {
  return { theme, isDark, setTheme }
}
