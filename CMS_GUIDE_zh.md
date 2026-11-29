# 网站与 Pages CMS 使用说明

网站采用 al-folio，保留模板样式、示例内容和功能，并新增独立的 Working Papers 导航。
模板中的爱因斯坦论文、简历、项目、课程和图片均为示例，不是账户持有人的真实信息。

## 首次启用

1. 仓库为 `ctime918/ctime918.github.io`，默认分支为 `main`。
2. 在 GitHub 仓库 **Settings → Pages → Build and deployment → Source** 中选择 **GitHub Actions**。
3. 在 **Actions → Deploy site** 查看构建。必要时点击 **Run workflow**。
4. 用 `ctime918` 登录 <https://app.pagescms.org/>，安装 Pages CMS GitHub App，仅授权这个网站仓库即可。
5. 在 Pages CMS 打开 `ctime918.github.io`，选择 `main`。根目录 `.pages.yml` 会配置编辑界面。

网站地址：<https://ctime918.github.io/>。

## 编辑位置

| 需要修改的内容                     | Pages CMS 中的位置                        |
| ---------------------------------- | ----------------------------------------- |
| 姓名、网站介绍、博客名称、主题开关 | Settings and CV → Website settings        |
| 首页简介、照片、联系方式、首页模块 | Website pages → About / Home              |
| 已发表论文                         | Research outputs → Publications           |
| 工作论文、预印本、在审论文         | Research outputs → Working Papers         |
| 新闻、博客、项目、课程             | Posts and projects 中对应栏目             |
| 电子邮箱和社交账号                 | Settings and CV → Social links            |
| 简历正文                           | Settings and CV → CV data (RenderCV YAML) |
| 下载版简历                         | Website pages → CV page → CV PDF          |
| 图片、论文 PDF                     | 对应字段中的上传选择器或 Media            |

Publications 和 Working Papers 分别保存为两个文件中的可增删列表。
点击列表的添加按钮填写一篇论文，保存后会自动提交到 GitHub；部署成功后网站更新。
两个列表独立显示，不会自动把稿件移入已发表栏目。接收或发表后，可自行移到 Publications。

## 论文填写规则

- `Authors` 用 `and` 分隔，例如 `Smith, Jane and Wang, Li`。
- 新记录只需填写标题、作者、年份；其他字段可按需填写。
- Working Papers 的 `Manuscript status` 可填写 `Under review`、`Revise and resubmit` 等。
- `Hide from the website` 可隐藏尚未准备公开的记录。
- Publications 的 `Show among selected publications` 控制首页精选论文。
- PDF、缩略图、头像可以直接上传；网站会自动适配 al-folio 所需路径。
- `Citation key` 可留空自动生成。示例论文的键被博客引用，保留示例博客时不要改这些键。
- 删除示例论文之前，可先删除对应的示例博客、项目或其中的示例引用。

## 技术说明

- `.pages.yml`：后台表单与媒体库配置；合并保存会保留未显示的模板设置。
- `_data/publications.yml`、`_data/working_papers.yml`：论文内容的唯一编辑来源。
- `_plugins/cms_bibliography.rb`：构建时生成 BibTeX，继续使用原版 al-folio 的论文卡片、摘要按钮和按年分组。
- `_pages/working-papers.md`：独立页面，与 Publications 平级。
- `.github/workflows/deploy.yml`：每次向 `main` 保存内容后构建并发布 GitHub Pages。
- 原模板的其他工作流（包括 CodeQL 安全检查）保持不变。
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
