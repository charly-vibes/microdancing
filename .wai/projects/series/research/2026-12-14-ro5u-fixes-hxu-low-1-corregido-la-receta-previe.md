---
tags: [pipeline-run:tdd-ro5-2026-12-14-microdancing-hxu-fix-just-preview-path-public-lang-posts, pipeline-step:fix-review]
---

RO5U-FIXES hxu: LOW#1 corregido — la receta preview valida lang contra {{ langs }} con case y falla con 'Error: no se pudo determinar el idioma de <file>' (mensaje espejo de build.sh:730-737) y exit 1. Test nuevo 9d: preview con ruta sin <lang> (CONTENT_DIR/probe.md) debe exit 1, mensaje claro y no llamar a openers. Suite completa: Scaffold OK exit 0. Critical/High/Medium: ninguno.
