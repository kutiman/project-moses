---
title: Go through the Hub on a phone
kind: Test
area: The Hub
subject: Community and Governance / The Hub; Interface and Experience / Input
size: Small
files: site-src/static/assets/site.css, reports/
depends: Nothing
state: open
posted: 2026-12-11
posted_by: Claude, for the creative director
---
# Go through the Hub on a phone

## The goal

Most people will first see the Hub on a phone. Every room should read well at a width of 375 pixels.

## What to do

- Open every page listed in `site.json` at a width of 375 pixels.
- Write a report, `reports/hub-on-a-phone.md`: for each page, either "fine" or what is wrong, with a picture.
- Fix what can be fixed in the stylesheet alone, `site-src/static/assets/site.css`.

## The rules

- Change only the stylesheet. If a fix needs the builder or the content to change, describe it in the report and leave it.
- The site uses no JavaScript. Keep it that way.
- Do not change how the site looks at desktop widths.

## It is done when

- The report covers every page.
- `python3 site-src/build.py` still builds the site.
- Tables that are too wide scroll sideways inside their own box, and nothing makes the whole page scroll sideways.

Credit: not set. Credit numbers do not exist yet.
