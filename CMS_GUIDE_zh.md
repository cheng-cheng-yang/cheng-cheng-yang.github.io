# 网站与 Pages CMS 使用说明

网站采用 al-folio，现已根据 Chengcheng Yang 的简历填入真实资料和照片。
Publications 与 Working Papers 独立管理；模板演示文章、虚构人物、课程和媒体已经清理。

## 首次启用

1. 仓库为 `cheng-cheng-yang/cheng-cheng-yang.github.io`，默认分支为 `main`。
2. 在 GitHub 仓库 **Settings → Pages → Build and deployment → Source** 中选择 **GitHub Actions**。
3. 在 **Actions → Deploy site** 查看构建。必要时点击 **Run workflow**。
4. 用 `cheng-cheng-yang` 登录 <https://app.pagescms.org/>，安装 Pages CMS GitHub App，仅授权这个网站仓库即可。
5. 在 Pages CMS 打开 `cheng-cheng-yang.github.io`，选择 `main`。根目录 `.pages.yml` 会配置编辑界面。

网站地址：<https://cheng-cheng-yang.github.io/>。

## 编辑位置

| 需要修改的内容                     | Pages CMS 中的位置                 |
| ---------------------------------- | ---------------------------------- |
| 姓名、网站介绍、博客名称、主题开关 | Settings and CV → Website settings |
| 首页简介、照片、联系方式、首页模块 | Website pages → About / Home       |
| 已发表论文                         | Research outputs → Publications    |
| 工作论文、预印本、在审论文         | Research outputs → Working Papers  |
| 新闻、博客、项目、课程             | Posts and projects 中对应栏目      |
| 电子邮箱和社交账号                 | Social Links                       |
| 简历正文                           | Settings and CV → CV Data          |
| 下载版简历                         | Website pages → CV page → CV PDF   |
| 图片、论文 PDF                     | 对应字段中的上传选择器或 Media     |

Publications 和 Working Papers 分别保存为两个文件中的可增删列表。
点击列表的添加按钮填写一篇论文，保存后会自动提交到 GitHub；部署成功后网站更新。
两个列表独立显示，不会自动把稿件移入已发表栏目。接收或发表后，可自行移到 Publications。

## 论文填写规则

- `Authors` 用 `and` 分隔，例如 `He, J. and Yang, Chengcheng`，保持原有作者顺序。网页统一按 APA 的作者格式显示其他作者（姓氏, 名字首字母）；Chengcheng Yang 始终显示全名。其他作者填入全名时，也会自动转为首字母。
- 新记录只需填写标题、作者、年份；其他字段可按需填写。
- Working Papers 的 `Manuscript status` 可填写 `Under review`、`Revise and resubmit` 等。
- `Hide from the website` 可隐藏尚未准备公开的记录。
- Publications 的 `Show among selected publications` 控制首页精选论文。
- PDF、缩略图、头像可以直接上传；网站会自动适配 al-folio 所需路径。
- `Citation key` 可留空自动生成。在博客中引用论文时请使用对应的键。
- Blog 和 News 目前为空，可以直接添加普通 Markdown 记录。

## 更新头像与圆形显示

1. 打开 **Website pages → About / Home → Profile**。
2. 在 **Profile photo** 上传或选择新照片。同名覆盖和选择新文件名都支持；上传后请确认字段中选中了这张照片。
3. 勾选 **Circular photo** 时，照片以正圆形裁剪显示；取消勾选则按原比例显示。上传的原图会保留。
4. 点击保存，在 GitHub **Actions → Deploy site** 等待本次发布完成，再打开网站查看。

原图和各尺寸 WebP 缩略图会自动使用同一个内容版本号。同名替换照片时，浏览器会请求新版本，无需手动修改文件名或清理缓存。

## 保存后出现 GitHub 检查提示

Pages CMS 会自行调整 YAML 换行、引号和 Markdown 空行。这些日常保存不再受到代码排版检查的限制。
首页、论文列表、社交图标、项目、教学、新闻、博客和设置都可以继续在 CMS 中编辑。

发布时仍会检查实际内容：YAML 是否有效、必填项是否存在、复选框是否正确、选中的图片或 PDF 是否已上传。
若发布失败，打开 **Deploy site → Check Pages CMS configuration**，提示会注明具体栏目、字段和需要重新选择的文件。

## 技术说明

- `.pages.yml`：后台表单与媒体库配置；合并保存会保留未显示的模板设置。
- `_data/publications.yml`、`_data/working_papers.yml`：论文内容的唯一编辑来源。
- `_plugins/cms_bibliography.rb`：构建时生成 BibTeX，继续使用原版 al-folio 的论文卡片、摘要按钮和按年分组。
- `_pages/working-papers.md`：独立页面，与 Publications 平级。
- `.github/workflows/deploy.yml`：每次向 `main` 保存内容后构建并发布 GitHub Pages。
- Prettier 继续检查代码、模板和开发文档；CMS 管理的内容由发布流程验证，不要求用户手动排版。
- CMS 回归检查使用独立的固定样例，不读取网站当前正文或头像设置作为测试数据；Circular 只需在后台开启或关闭。
- 头像和图片通过 `_includes/figure.liquid`、`_plugins/cms_images.rb` 支持圆形裁剪和响应式图片的同名更新。
- CodeQL 等原有代码检查继续保留。
- 根目录的 `.pages.yml` 和本说明不会出现在公开网站中。

本地构建需要 Ruby 3.3.5 和 Node.js：

```sh
bundle install
npm ci
bundle exec jekyll build
bundle exec jekyll serve
```

发布后仍可继续修改主题和功能。不要直接修改忽略的生成文件
`_bibliography/cms_publications.bib` 或 `_bibliography/working_papers.bib`。

## 主页底部社交图标

在 Pages CMS 左侧直接打开 **Social Links**。每一条记录控制一个图标：

- **Show This Icon**：显示开关，关闭后保留记录和链接。
- **Icon**：选择 Email、ORCID、LinkedIn、Google Scholar、GitHub 等图标。
- **Display Name**：鼠标悬停及无障碍显示名称，可留空使用默认名称。
- **Full Link**：粘贴完整链接；邮箱也可以直接填写邮件地址。

可新增、删除和调整记录顺序，保存后自动发布。主页目前显示 Email、ORCID、LinkedIn 和 Google Scholar；CV 图标已移除，CV 页面上的下载链接独立管理。

社交信息的唯一编辑来源为 `_data/social_links.yml`；网站搜索和学术资料兼容信息会根据启用的记录同步。
