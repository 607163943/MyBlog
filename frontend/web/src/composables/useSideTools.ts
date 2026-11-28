import { ref } from 'vue'

const STORAGE_KEY = 'myblog-side-tools-expanded'

function readStoredExpanded(): boolean {
  try {
    // 默认展开：只有明确存过 '0' 才收起
    return localStorage.getItem(STORAGE_KEY) !== '0'
  } catch {
    return true
  }
}

/**
 * 右下角工具组：控制「主题 / 侧栏」两个按钮是否显示（齿轮按钮本身始终显示），
 * 与主题、侧栏显隐一样持久化到 localStorage。
 */
const toolsExpanded = ref(readStoredExpanded())

function setToolsExpanded(expanded: boolean) {
  toolsExpanded.value = expanded

  try {
    localStorage.setItem(STORAGE_KEY, expanded ? '1' : '0')
  } catch {
    // 隐私模式等无法写入的场景下忽略，状态仅在本次会话内生效
  }
}

function toggleTools() {
  setToolsExpanded(!toolsExpanded.value)
}

export function useSideTools() {
  return { toolsExpanded, setToolsExpanded, toggleTools }
}
