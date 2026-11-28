<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { Crepe } from '@milkdown/crepe'
import { setCodeMirrorTheme } from '@milkdown/crepe/feature/code-mirror'
import '@milkdown/crepe/theme/common/style.css'
import '@milkdown/crepe/theme/frame.css'
import { uploadImage } from '@/api/upload'

const props = withDefaults(
  defineProps<{
    modelValue?: string
    placeholder?: string
  }>(),
  {
    modelValue: '',
    placeholder: '请输入文章正文...',
  },
)

const emit = defineEmits<{
  'update:modelValue': [value: string]
}>()

const editorRef = ref<HTMLDivElement>()
let crepe: Crepe | null = null
let creating = false
let destroyed = false

/** Crepe 的 onUpload 只接收图片 URL，fileId 由后端保存文章时按 Markdown URL 反查 */
async function handleImageUpload(file: File) {
  const { url } = await uploadImage(file)
  return url
}

onMounted(async () => {
  if (!editorRef.value) {
    return
  }

  const instance = new Crepe({
    root: editorRef.value,
    defaultValue: props.modelValue,
    featureConfigs: {
      // 关闭 Crepe 自绘的虚拟光标，改用浏览器原生的插入光标与闪烁逻辑
      [Crepe.Feature.Cursor]: { virtual: false },
      [Crepe.Feature.Placeholder]: { text: props.placeholder },
      [Crepe.Feature.ImageBlock]: {
        onUpload: handleImageUpload,
        blockUploadButton: '上传图片',
        blockUploadPlaceholderText: '或粘贴图片链接',
        blockConfirmButton: '确认',
        blockCaptionPlaceholderText: '填写图片说明',
        inlineUploadButton: '上传',
        inlineUploadPlaceholderText: '或粘贴图片链接',
        inlineConfirmButton: '确认',
      },
    },
  })
  crepe = instance

  instance.on((listener) => {
    listener.markdownUpdated((_ctx, markdown) => {
      emit('update:modelValue', markdown)
    })
  })

  creating = true
  await instance.create()
  creating = false

  // Crepe 默认给代码区套 oneDark 深色高亮，编辑器是浅色底，切换为 CodeMirror 默认浅色高亮
  instance.editor.action(setCodeMirrorTheme([]))

  if (destroyed) {
    await instance.destroy()
    if (crepe === instance) {
      crepe = null
    }
  }
})

onBeforeUnmount(() => {
  destroyed = true
  if (crepe && !creating) {
    void crepe.destroy()
    crepe = null
  }
})
</script>

<template>
  <div ref="editorRef" class="markdown-editor"></div>
</template>

<style scoped lang="scss">
.markdown-editor {
  width: 100%;
  overflow: hidden;
  background-color: var(--el-bg-color);
  border: 1px solid var(--el-border-color);
  border-radius: var(--el-border-radius-base);

  :deep(.milkdown) {
    min-height: 520px;
    --crepe-color-background: var(--el-bg-color);
    --crepe-color-surface: var(--el-bg-color-overlay);
    --crepe-color-surface-low: var(--el-fill-color-light);
    --crepe-color-outline: var(--el-text-color-placeholder);
    --crepe-color-primary: var(--el-color-primary);
    --crepe-color-error: var(--el-color-danger);
    --crepe-shadow-1: var(--el-box-shadow-light);
    --crepe-shadow-2: var(--el-box-shadow-light);
    --crepe-font-title:
      'Helvetica Neue', Helvetica, 'PingFang SC', 'Hiragino Sans GB', 'Microsoft YaHei', Arial,
      sans-serif;
    --crepe-font-default:
      'Helvetica Neue', Helvetica, 'PingFang SC', 'Hiragino Sans GB', 'Microsoft YaHei', Arial,
      sans-serif;

    // 代码块：浅灰底 + 浅色高亮，便于在编辑器中辨识示例代码
    .milkdown-code-block {
      background: var(--el-fill-color-light);

      .cm-editor,
      .cm-gutters {
        background: var(--el-fill-color-light);
      }
    }

    // 浮层（斜杠菜单 / 工具条 / 行首手柄）的高亮统一走 Element Plus 主色
    .milkdown-slash-menu,
    .milkdown-toolbar,
    .milkdown-block-handle {
      --crepe-color-hover: var(--el-color-primary-light-9);
      --crepe-color-selected: var(--el-color-primary-light-8);
    }

    // 斜杠菜单：白底 + 细边框 + 4px 圆角 + 浅阴影，与 Element Plus 弹层一致
    .milkdown-slash-menu {
      overflow: hidden;
      background: var(--el-bg-color-overlay);
      border: 1px solid var(--el-border-color-light);
      border-radius: var(--el-border-radius-base);
      box-shadow: var(--el-box-shadow-light);
      color: var(--el-text-color-regular);
      font-size: 14px;

      .tab-group {
        padding: 8px 8px 0;
        border-bottom: 1px solid var(--el-border-color-lighter);

        ul {
          padding: 0 0 8px;
          gap: 4px;
        }

        li {
          padding: 4px 12px;
          border-radius: var(--el-border-radius-base);
          color: var(--el-text-color-regular);
          font-size: 14px;
          font-weight: 500;
          line-height: 20px;

          &:hover {
            background: var(--el-color-primary-light-9);
            color: var(--el-color-primary);
          }

          &.selected {
            color: var(--el-color-primary);
          }
        }
      }

      .menu-groups {
        padding: 4px 8px 8px;
        max-height: 400px;
        scrollbar-width: thin;
        scrollbar-color: var(--el-border-color-darker) transparent;

        &::-webkit-scrollbar {
          width: 6px;
        }

        &::-webkit-scrollbar-thumb {
          background: var(--el-border-color-darker);
          border-radius: 3px;

          &:hover {
            background: var(--el-text-color-placeholder);
          }
        }

        &::-webkit-scrollbar-track {
          background: transparent;
        }
      }

      .menu-group {
        h6 {
          padding: 8px 10px 4px;
          color: var(--el-text-color-secondary);
          font-size: 12px;
          font-weight: 400;
          line-height: 16px;
          text-transform: none;
        }

        li {
          min-width: 220px;
          gap: 10px;
          padding: 7px 10px;
          border-radius: var(--el-border-radius-base);

          > span:not(.milkdown-icon) {
            font-size: 14px;
            font-weight: 400;
            line-height: 20px;
          }

          svg {
            width: 18px;
            height: 18px;
            color: var(--el-text-color-secondary);
            fill: var(--el-text-color-secondary);
          }

          &.hover,
          &.active {
            color: var(--el-color-primary);

            svg {
              color: var(--el-color-primary);
              fill: var(--el-color-primary);
            }
          }
        }

        + .menu-group::before {
          margin: 2px 4px;
          background: var(--el-border-color-lighter);
        }
      }
    }

    // 选中文字后的格式工具条
    .milkdown-toolbar {
      padding: 2px;
      background: var(--el-bg-color-overlay);
      border: 1px solid var(--el-border-color-light);
      border-radius: var(--el-border-radius-base);
      box-shadow: var(--el-box-shadow-light);

      .divider {
        height: 18px;
        margin: 7px 4px;
        background: var(--el-border-color-lighter);
      }

      .toolbar-item {
        display: flex;
        align-items: center;
        justify-content: center;
        width: 30px;
        height: 30px;
        margin: 2px;
        padding: 0;
        border-radius: var(--el-border-radius-base);

        svg {
          width: 18px;
          height: 18px;
          color: var(--el-text-color-regular);
          fill: var(--el-text-color-regular);
        }

        &:hover svg,
        &.active svg {
          color: var(--el-color-primary);
          fill: var(--el-color-primary);
        }
      }
    }

    // 行首的 + / 拖拽手柄
    .milkdown-block-handle {
      .operation-item {
        display: flex;
        align-items: center;
        justify-content: center;
        width: 32px;
        height: 32px;
        padding: 0;
        border-radius: var(--el-border-radius-base);

        svg {
          width: 20px;
          height: 20px;
          fill: var(--el-text-color-secondary);
        }

        &:hover svg,
        &.active svg {
          fill: var(--el-color-primary);
        }
      }
    }

    // 链接预览 / 编辑气泡
    .milkdown-link-preview > .link-preview,
    .milkdown-link-edit > .link-edit {
      background: var(--el-bg-color-overlay);
      border: 1px solid var(--el-border-color-light);
      border-radius: var(--el-border-radius-base);
      box-shadow: var(--el-box-shadow-light);
    }

    .milkdown-link-preview > .link-preview {
      height: 30px;
      padding: 3px 8px;
      gap: 6px;

      .link-icon,
      .button {
        border-radius: var(--el-border-radius-base);

        &:hover {
          background: var(--el-color-primary-light-9);

          svg {
            color: var(--el-color-primary);
            fill: var(--el-color-primary);
          }
        }
      }

      .link-display {
        font-size: 14px;
      }
    }

    .milkdown-link-edit > .link-edit {
      height: 30px;
      padding: 3px 8px 3px 16px;
      gap: 6px;

      .input-area {
        font-size: 14px;
      }

      .button {
        border-radius: var(--el-border-radius-base);

        &:hover {
          background: var(--el-color-primary-light-9);

          svg {
            color: var(--el-color-primary);
            fill: var(--el-color-primary);
          }
        }
      }
    }
  }
}
</style>
