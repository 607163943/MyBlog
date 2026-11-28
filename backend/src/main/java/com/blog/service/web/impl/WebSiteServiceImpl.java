package com.blog.service.web.impl;

import com.blog.common.Constants;
import com.blog.mapper.ArticleMapper;
import com.blog.mapper.UserMapper;
import com.blog.pojo.po.User;
import com.blog.pojo.vo.web.WebSiteOwnerVO;
import com.blog.pojo.vo.web.WebSiteStatisticsVO;
import com.blog.service.web.WebSiteService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

/**
 * 前台站点信息服务实现
 */
@Service
@RequiredArgsConstructor
public class WebSiteServiceImpl implements WebSiteService {

    private final ArticleMapper articleMapper;

    private final UserMapper userMapper;

    @Override
    public WebSiteStatisticsVO getStatistics() {
        WebSiteStatisticsVO statistics = articleMapper.selectWebSiteStatistics();
        if (statistics == null) {
            return new WebSiteStatisticsVO(0L, 0L, 0L, 0L);
        }
        return statistics;
    }

    @Override
    public WebSiteOwnerVO getOwner() {
        User owner = userMapper.selectById(Constants.OWNER_USER_ID);
        if (owner == null) {
            // 站长数据缺失时返回空对象，由前端回退到静态兜底资料
            return new WebSiteOwnerVO();
        }
        return new WebSiteOwnerVO(owner.getNickname(), owner.getAvatar());
    }
}
