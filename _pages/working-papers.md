---
layout: page
permalink: /working-papers/
title: working papers
description: Research in progress, preprints, and manuscripts under review.
nav: true
nav_order: 3
---

{% assign visible_papers = site.data.working_papers | where_exp: 'paper', 'paper.draft != true' %}
{% if visible_papers.size > 0 %}
{% include bib_search.liquid %}

<div class="publications">
  {% bibliography --file working_papers %}
</div>
{% else %}
<p>Working papers will be added here.</p>
{% endif %}
