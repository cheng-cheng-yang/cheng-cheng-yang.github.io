# cheng-cheng-yang.github.io

Academic website based on [al-folio](https://github.com/alshedivat/al-folio), with a separate Working Papers page and Pages CMS editing.

- Website: <https://cheng-cheng-yang.github.io/>
- Editor: <https://app.pagescms.org/>
- [中文使用说明](CMS_GUIDE_zh.md)
- [al-folio documentation](docs/README.md)

Content and the portrait are based on Chengcheng Yang’s November 2026 CV. Template demonstrations have been removed. Blog and News are ready for future entries.

## Setup

1. In **Settings → Pages**, select **GitHub Actions** as the source.
2. Sign in to Pages CMS as `cheng-cheng-yang`, authorize this repository, and open the `main` branch.
3. Edit **Research outputs → Publications** or **Working Papers**, then save. Each save triggers a new deployment.

The two paper lists are stored in `_data/publications.yml` and `_data/working_papers.yml`. A site plugin generates bibliography files at build time and uses the original al-folio publication renderer.

## Local development

Use Ruby 3.3.5, Node.js, ImageMagick, and Python with `nbconvert` installed.

```sh
bundle install
npm ci
bundle exec jekyll serve
```

## Checks

```sh
python bin/check_cms_config.py
bundle exec ruby test/cms_bibliography_test.rb
npm run lint:prettier
bundle exec jekyll build
```

The original al-folio license and theme credits are retained.
