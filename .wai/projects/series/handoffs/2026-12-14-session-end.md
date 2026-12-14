---
date: 2026-12-14
project: series
phase: research
---

# Session Handoff

## What Was Done

- Completado **microdancing-x6n.5** (commit `26c7125`): serie Resonant Coding publicada en es/en — frontmatter `series`/`series_order` en los 4 posts, `series-resonant-coding` en metadata, etiqueta de serie texto plano en tarjetas del índice, llms.txt con sección Series (4 URLs), README con sección `## Series`. Run `tdd-ro5` completo (rojo→verde→refactor→RO5U pass 0C/0H/1M/3L→ledger) y cerrado.
- **x6n.3 des-deferida** y rescopeada: la etiqueta de tarjeta del índice ya vive en x6n.5; queda página de serie por idioma + variable `page-h1`.
- Épica `microdancing-x6n`: queda x6n.3 (página de serie), x6n.4 (RSS, aún deferred), x6n.6 (decisión HITL).

## Key Decisions

- El solapamiento del AC de x6n.5 con la etiqueta de tarjeta de x6n.3 se resolvió implementándola en x6n.5 y recortando x6n.3 (nota en el ticket).
- Numeración posicional y "Parte N de M" reutilizados sin copy nuevo (HITL de x6n.5 satisfecho por el copy ya revisado en x6n.2).

## Gotchas & Surprises

- La primera aserción de la sección 12 del test falló por culpa del test, no del build: el índice de D2 también contiene una tarjeta CON serie (only-part). Se corrigió para verificar la tarjeta de `standalone` específicamente.

## Open Questions

- x6n.6 espera decisión del autor sobre `drafts/` y `just publish` (3 opciones en el ticket).

## Next Steps

1. Pipeline para **x6n.3** (página de serie por idioma + page-h1).
2. Des-defer **x6n.4** (categoría de serie en RSS) y su pipeline.
3. **x6n.6**: pedir decisión HITL al autor, implementar la opción elegida, cerrar la épica.

## Context

### open_issues

```
○ microdancing-a82 P1 Verificar accesibilidad con navegador y lector de pantalla reales
○ microdancing-5yk P2 Configurar Buttondown y dominio de envío del newsletter
○ microdancing-x6n P2 [epic] Series de posts: agrupar posts que comparten un tema
├── ○ microdancing-x6n.3 P3 Página de serie por idioma reutilizando templates/index.html (rescopeada)
├── ○ microdancing-x6n.6 P3 Decidir que pasa con la receta just publish y el directorio drafts/
○ microdancing-837 P3 [bug] render_template sustituye en pasadas sucesivas (inyeccion de plantilla)
○ microdancing-8pp P3 series: extraer series_prepare a scripts/series.py cuando haya segundo consumidor
○ microdancing-dnr P3 docs: apply README front-door standard v0.4 (§5.1)
○ microdancing-hxu P3 [bug] just preview apunta a public/posts/... (ruta que el build no genera)
○ microdancing-py7 P3 [bug] series: una clave series: vacia se ignora en silencio
○ microdancing-xya P3 Auditar accesibilidad del sitio portfolio charly-vibes.github.io
```
