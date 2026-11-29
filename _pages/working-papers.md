---
layout: page
permalink: /working-papers/
title: Working Papers
description: Research manuscripts in revision and under review.
nav: true
nav_order: 2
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
