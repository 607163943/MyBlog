/** 站点统计信息 */
export interface SiteStatisticsVO {
  articleCount: number
  categoryCount: number
  tagCount: number
  viewCount: number
}

/** 站长信息 */
export interface SiteOwnerVO {
  nickname: string | null
  avatar: string | null
}
