/** 前台评论信息（二级树） */
export interface CommentVO {
  id: number
  parentId: number
  replyToId: number
  nickname: string
  content: string
  replyToNickname: string | null
  /** 是否为站长本人的评论（后端按评论邮箱与站长邮箱比对） */
  isOwner: boolean
  createTime: string
  children: CommentVO[]
}

/** 评论提交参数 */
export interface CommentSubmitDTO {
  nickname: string
  email?: string
  content: string
  replyToId?: number
}
