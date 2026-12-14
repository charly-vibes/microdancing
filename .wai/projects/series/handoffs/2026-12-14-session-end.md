---
date: 2026-12-14
project: series
phase: research
---

# Session Handoff

## What Was Done

- **Épica microdancing-x6n (series de posts) COMPLETA**: los 6 hijos cerrados.
  - `x6n.5` (`26c7125`): serie Resonant Coding publicada en es/en — frontmatter series/series_order en los 4 posts, `series-resonant-coding` en metadata, etiqueta texto plano en tarjetas del índice, llms.txt con sección Series, README `## Series`.
  - `x6n.3` (`3f715a6`): página de serie por idioma `public/<lang>/series/<id>.html` (h1 visible con nombre de serie, tarjetas en orden, rutas `../../assets` y `../posts/`), template index parametrizado (page-title/description/h1/h1-class/asset-prefix) con índice byte-idéntico; refactor `load_site_vars` + `post_card_html`.
  - `x6n.4` (`bc34af7`): `<category domain="charly-vibes.github.io">` en el feed RSS para items con serie (escape XML probado con `&`/`<>`); items sin serie byte-idénticos.
  - `x6n.6` (`a68e03f`): decisión HITL del autor — **opción 2**: recetas `publish`/`drafts` eliminadas del justfile (maquinaria muerta), README `## Borradores` documenta el flujo rama/PR.
  - Épica `microdancing-x6n` cerrada (`8e8d721`).
- Cada ticket con pipeline `tdd-ro5` completo: rojo → verde → refactor con testers distintos (spawns), RO5U pass (0 críticos/0 altos en los tres), ledger, aprobación humana en ship-close.
- `just ci` exit 0 al cierre (check-deps, test, test-a11y, test-newsletter, build, test-scaffold, test-series).

## Key Decisions

- El solape del AC de x6n.5 con la etiqueta de tarjeta de x6n.3 se resolvió implementándola en x6n.5 y rescopeando x6n.3 (nota en el ticket).
- x6n.6: opción 2 elegida por el autor (borrar recetas muertas; flujo real = escribir directo en content/posts/<lang>/ en rama/PR).

## Gotchas & Surprises

- `$(...)` en strings de `wai add "..."` se evalúa en bash — los artifacts con shell-literals deben registrarse vía `--file`.
- El tag `pipeline-step:` del artifact sale del **step del run**, no de la fase del proyecto: si el run sigue en `red`, los design artifacts salen etiquetados red. Avanzar el run antes de registrar el siguiente artifact.
- Los arrays `SERIES_*` se resetean por idioma: `build_feed` no puede usarlos (corre fuera del loop) — lee la clave `series` del post y usa `series_title`.
- `$()` recorta newlines finales: `post_card_html` necesita newline explícito en los llamadores.
- El spawn de test lane avanzó el pipeline por su cuenta una vez (mandato amplio); sin daño, pero conviene acotar el mandato.

## Open Questions

- Push: 11 commits locales en `main` sin push (requiere autorización explícita del autor).

## Next Steps

1. `git push` (al autorizarse) y verificar CI verde en GitHub Actions (Deploy Blog corre test-series desde `01ac729`).
2. Verificar el sitio desplegado: serie en tarjetas, páginas `/es/series/resonant-coding.html` y `/en/series/resonant-coding.html`, categorías en `/es/rss.xml`.
3. Pendientes fuera de la épica: `a82` (P1, auditoría manual navegador/lector de pantalla), `5yk` (P2, Buttondown), P3 pequeños (`837`, `8pp`, `py7`, `hxu`, `dnr`), `xya` (otro repo).

## Context

### open_issues

```
○ microdancing-a82 P1 Verificar accesibilidad con navegador y lector de pantalla reales
○ microdancing-5yk P2 Configurar Buttondown y dominio de envío del newsletter
○ microdancing-dnr P3 docs: apply README front-door standard v0.4 (§5.1)
○ microdancing-xya P3 Auditar accesibilidad del sitio portfolio charly-vibes.github.io
○ microdancing-hxu P3 [bug] just preview apunta a public/posts/... (ruta que el build no genera)
○ microdancing-837 P3 [bug] render_template sustituye en pasadas sucesivas (inyeccion de plantilla)
○ microdancing-8pp P3 series: extraer series_prepare a scripts/series.py cuando haya segundo consumidor
○ microdancing-py7 P3 [bug] series: una clave series: vacia se ignora en silencio
```
