package com.blog.pojo.vo.web;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 前台站长信息
 * 仅返回公开展示所需的昵称与头像，不包含用户名、邮箱等私密信息
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class WebSiteOwnerVO {

    /**
     * 站长昵称
     */
    private String nickname;

    /**
     * 站长头像地址
     */
    private String avatar;
}
