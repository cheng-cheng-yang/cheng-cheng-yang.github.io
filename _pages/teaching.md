---
layout: page
permalink: /teaching/
title: Teaching
description: Teaching experience in anthropology, qualitative research, and urban culture.
nav: true
nav_order: 4
---

I have taught undergraduate courses as a lecturer at Hangzhou City University and Shanghai Open University, and worked as a teaching assistant at Zhejiang University. I have also provided research supervision support for MA and MPA students.

{% assign courses = site.teachings | sort: 'importance' %}
{% for course in courses %}
## [{{ course.title }}]({{ course.url | relative_url }})

**{{ course.institution }} · {{ course.role }} · {{ course.period }}**

{{ course.description }}

{% endfor %}
