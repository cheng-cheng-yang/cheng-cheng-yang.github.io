---
layout: page
title: Projects
permalink: /projects/
description: Current and past research on heritage, communities, and cultural governance.
nav: true
nav_order: 3
---

{% assign projects = site.projects | sort: 'importance' %}
{% for project in projects %}
## [{{ project.title }}]({{ project.url | relative_url }})

{{ project.description }}

{% endfor %}
