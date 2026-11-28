package com.blog.service.admin;

import com.baomidou.mybatisplus.extension.service.IService;
import com.blog.pojo.dto.admin.ArticleDTO;
import com.blog.pojo.dto.admin.ArticlePageQueryDTO;
import com.blog.pojo.po.Article;
import com.blog.pojo.vo.admin.ArticleDetailVO;
import com.blog.pojo.vo.admin.ArticleSortVO;
import com.blog.pojo.vo.admin.ArticleVO;
import com.blog.pojo.vo.PageVO;

import java.util.List;

/**
 * 文章服务
 */
public interface ArticleService extends IService<Article> {

    /**
     * 分页查询文章
     */
    PageVO<ArticleVO> pageQuery(ArticlePageQueryDTO dto);

    /**
     * 根据 ID 查询文章详情
     */
    ArticleDetailVO getArticleById(Integer id);

    /**
     * 新增文章
     */
    void addArticle(ArticleDTO dto);

    /**
     * 修改文章
     */
    void updateArticle(ArticleDTO dto);

    /**
     * 删除单个文章
     */
    void deleteArticle(Integer id);

    /**
     * 批量删除文章
     */
    void deleteArticles(List<Integer> ids);

    /**
     * 查询分类内已发布文章排序列表
     */
    List<ArticleSortVO> listCategorySort(Integer categoryId);

    /**
     * 批量调整分类内文章排序
     */
    void updateCategorySort(Integer categoryId, List<Integer> ids);
}
