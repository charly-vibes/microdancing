---
tags: [pipeline-run:tdd-ro5-2026-12-14-microdancing-hxu-fix-just-preview-path-public-lang-posts, pipeline-step:orient]
---

ORIENT hxu: justfile preview recipe apunta a {{output_dir}}/posts/<slug>.html pero el build emite public/<lang>/posts/<slug>.html (scripts/build.sh:132). Fix: derivar lang del dirname del post y abrir {{output_dir}}/$lang/posts/<slug>.html. Ticket microdancing-hxu (P3, bug). Hallazgo M4 del RO5U de x6n.1.
