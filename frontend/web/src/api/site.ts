import request from '@/util/request'
import type { SiteOwnerVO, SiteStatisticsVO } from '@/types/site'

/** 查询站点统计信息 */
export function getSiteStatistics() {
  return request<SiteStatisticsVO>({
    url: '/web/site/statistics',
    method: 'get',
  })
}

/** 查询站长信息 */
export function getSiteOwner() {
  return request<SiteOwnerVO>({
    url: '/web/site/owner',
    method: 'get',
  })
}
