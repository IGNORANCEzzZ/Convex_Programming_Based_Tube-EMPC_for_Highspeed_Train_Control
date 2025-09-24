# Git 操作指南

本文档介绍如何将修改的代码推送到远程GitHub仓库。

## 常用Git命令流程

### 1. 检查当前状态
```bash
git status
```
查看当前工作目录的状态，包括已修改、已暂存和未跟踪的文件。

### 2. 查看远程仓库
```bash
git remote -v
```
显示当前配置的远程仓库地址。

### 3. 添加文件到暂存区
```bash
# 添加特定文件
git add filename.m

# 添加所有修改的文件
git add .

# 添加所有MATLAB文件
git add *.m
```

### 4. 提交更改
```bash
git commit -m "描述你的更改内容"
```
例如：
```bash
git commit -m "重新组织项目结构，添加README文档"
```

### 5. 推送到远程仓库
```bash
# 推送到主分支
git push origin main

# 如果是第一次推送新分支
git push -u origin main
```

## 完整工作流程示例

```bash
# 1. 检查状态
git status

# 2. 添加所有更改
git add .

# 3. 提交更改
git commit -m "重构项目：整理代码结构，完善文档"

# 4. 推送到远程
git push origin main
```

## 处理大文件问题

如果遇到大文件（>100MB）推送失败，需要使用Git LFS：

### 安装和配置Git LFS
```bash
# 安装Git LFS（如果尚未安装）
git lfs install

# 跟踪大文件类型
git lfs track "*.tif"
git lfs track "*.fig"
git lfs track "*.log"

# 添加.gitattributes文件
git add .gitattributes
git commit -m "添加Git LFS配置"
```

### 迁移现有大文件到LFS
```bash
git lfs migrate import --include="*.tif,*.fig,*.log" --everything
```

## 常见问题解决

### 1. 推送被拒绝（文件太大）
- 使用Git LFS处理大文件
- 或者将大文件移到.gitignore中忽略

### 2. 合并冲突
```bash
# 拉取最新更改
git pull origin main

# 解决冲突后
git add .
git commit -m "解决合并冲突"
git push origin main
```

### 3. 撤销最后一次提交（本地）
```bash
# 撤销提交但保留更改
git reset --soft HEAD~1

# 完全撤销提交和更改
git reset --hard HEAD~1
```

### 4. 查看提交历史
```bash
git log --oneline
```

## 最佳实践

1. **频繁提交**：将相关的更改组织成小的、逻辑性的提交
2. **清晰的提交信息**：使用描述性的提交消息
3. **推送前检查**：使用`git status`确认要提交的内容
4. **处理大文件**：使用Git LFS或.gitignore
5. **定期同步**：定期pull远程更改以避免冲突

## 项目特定说明

对于本项目，建议的提交流程：

```bash
# 检查状态
git status

# 添加源码文件
git add src/

# 添加示例和文档
git add examples/ docs/ README.md

# 提交代码结构更改
git commit -m "重构：重新组织项目文件结构
- 将核心算法移至src/algorithms/
- 将优化模块移至src/optimization/
- 将工具函数移至src/utils/
- 更新README文档和使用说明"

# 推送到远程
git push origin main
```

## 忽略文件设置

创建`.gitignore`文件来忽略不需要版本控制的文件：
```
# MATLAB生成的文件
*.asv
*.mex*

# 数据文件（可选）
*.xlsx
data/results/

# 日志文件
*.log

# 仿真结果图片（大文件）
仿真结果/
*.tif
*.fig

# 临时文件
*.tmp
```