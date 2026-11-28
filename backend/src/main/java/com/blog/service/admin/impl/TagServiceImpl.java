package com.blog.service.admin.impl;

import cn.hutool.core.bean.BeanUtil;
import cn.hutool.core.util.StrUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.blog.enums.TagExceptionEnum;
import com.blog.exception.BusinessException;
import com.blog.mapper.TagMapper;
import com.blog.pojo.dto.admin.TagDTO;
import com.blog.pojo.dto.PageQueryDTO;
import com.blog.pojo.dto.admin.TagPageQueryDTO;
import com.blog.pojo.po.Tag;
import com.blog.pojo.vo.PageVO;
import com.blog.pojo.vo.admin.TagVO;
import com.blog.service.admin.TagService;
import com.blog.util.PageUtil;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/**
 * 标签服务实现
 */
@Service
public class TagServiceImpl extends ServiceImpl<TagMapper, Tag> implements TagService {

    @Override
    public PageVO<TagVO> pageQuery(TagPageQueryDTO dto) {
        PageQueryDTO query = PageUtil.checkPage(dto);

        Page<Tag> pageResult = lambdaQuery()
                .like(StrUtil.isNotBlank(dto.getName()), Tag::getName, dto.getName())
                .orderByAsc(Tag::getId)
                .page(new Page<>(query.getPage(), query.getPageSize()));

        List<TagVO> records = BeanUtil.copyToList(pageResult.getRecords(), TagVO.class);

        PageVO<TagVO> pageVO = new PageVO<>();
        pageVO.setRecords(records);
        pageVO.setTotal(pageResult.getTotal());
        pageVO.setSize(pageResult.getSize());
        pageVO.setPages(pageResult.getPages());
        return pageVO;
    }

    @Override
    public TagVO getTagById(Integer id) {
        Tag tag = getById(id);
        if (tag == null) {
            throw new BusinessException(TagExceptionEnum.TAG_NOT_FOUND);
        }
        return BeanUtil.copyProperties(tag, TagVO.class);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void addTag(TagDTO dto) {
        String name = dto.getName().trim();
        checkNameUnique(name, null);

        Tag tag = new Tag();
        tag.setName(name);
        save(tag);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void updateTag(TagDTO dto) {
        Tag existing = getById(dto.getId());
        if (existing == null) {
            throw new BusinessException(TagExceptionEnum.TAG_NOT_FOUND);
        }
        String name = dto.getName().trim();
        checkNameUnique(name, dto.getId());

        Tag tag = new Tag();
        tag.setId(dto.getId());
        tag.setName(name);
        updateById(tag);
    }

    @Override
    public void deleteTag(Integer id) {
        if (id == null || !removeById(id)) {
            throw new BusinessException(TagExceptionEnum.TAG_NOT_FOUND);
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deleteTags(List<Integer> ids) {
        if (ids == null || ids.isEmpty()) {
            throw new BusinessException(TagExceptionEnum.TAG_DELETE_IDS_REQUIRED);
        }
        removeByIds(ids);
    }

    /**
     * 校验标签名称唯一
     */
    private void checkNameUnique(String name, Integer excludeId) {
        LambdaQueryWrapper<Tag> wrapper = new LambdaQueryWrapper<Tag>().eq(Tag::getName, name);
        if (excludeId != null) {
            wrapper.ne(Tag::getId, excludeId);
        }
        if (count(wrapper) > 0) {
            throw new BusinessException(TagExceptionEnum.TAG_NAME_EXISTS);
        }
    }
}
