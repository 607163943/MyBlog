import defaultAvatarUrl from '@/assets/avatar.svg'

/**
 * 站点静态资料
 * 站长昵称、头像以 /web/site/owner 接口为准，这里只保留接口不可用时的兜底值；
 * 简介、社交链接、版权等信息没有对应的数据库表，集中在这里维护
 */
export const siteConfig = {
  nickname: 'Lirenmi',
  /** 通用默认头像：站长头像兜底，也用于评论者占位，不代表站长本人 */
  defaultAvatar: defaultAvatarUrl,
  bio: '记录开发实践，分享技术经验，探索更多有趣的东西。',
  description: '这是我的个人博客，会分享关于编程、写作、思考相关的任何内容。',
  github: '#',
  gitee: '#',
  email: 'lirenmi@163.com',
  copyright: 'Copyright © 2016 - 2026 Lirenmi Designed by Lirenmi',
}
