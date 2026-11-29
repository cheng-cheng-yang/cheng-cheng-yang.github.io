---
layout: page
title: Blog
permalink: /blog/
description: Notes on heritage, communities, and ethnographic research.
nav: true
nav_order: 6
---

{% if site.posts.size > 0 %}
{% for post in site.posts %}
## [{{ post.title }}]({{ post.url | relative_url }})

{{ post.date | date: '%B %d, %Y' }}

{{ post.description }}
{% endfor %}
{% else %}
Posts will be added here.
{% endif %}
