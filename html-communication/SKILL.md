---
name: html-communication
description: Write a response as one HTML page in the repo's `.htmls/` directory. Use when the prompt includes "html page".
---

# HTML Communication

1. Make the `.htmls/` directory if it does not exist.
2. Make sure that the repository ignores the `.htmls/` directory.
3. Make the html as one HTML file in the `.htmls/` directory.
4. Use good visual design.
5. Add visualizations when they help the reader understand better.
6. Use the T3 Chat theme, supporting both dark and light modes via `prefers-color-scheme`:
   - Dark: canvas `#1f1a24`, sidebar/alt `#171018`, surface `#29232d`, raised `#2c2631`, border `#27242c` (strong `#322028`), input `#302029`, text `#f9f8fb`, muted `#e7d0dd`, subtle `#968d9f`, code `#d8c3ef`, accent `#db2777`, deep accent `#a3004c`, accent foreground `#fbd0e8`, highlight `#f472b6`.
   - Light: canvas `#fdf7fd`, sidebar/alt `#f2e1f4`, surface `#faf3fb`, raised `#fdfafd`, border `#eee1ed`, input `#e7c1dc`, text `#501854`, muted `#ac1668`, subtle `#8b5f90`, code `#673c8b`, accent `#db2777`, accent foreground `#ffffff`, secondary `#f1c4e6`.
7. Include a creation timestamp in the plan.
8. Load the `postplan` skill.
9. Obey the `postplan` skill.
10. Upload the HTML plan to Postplan.
11. Give the Postplan URL to the user.
