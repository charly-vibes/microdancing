---
date: 2026-12-14
project: series
phase: research
---

# Session Handoff

## What Was Done

- Renovación de estado: x6n.2 (frontmatter series/series_order + nav "Parte N de M") está cerrado y el run `tdd-ro5` completado se cerró con `wai close`.
- Verificado: HEAD `6967c2f` en `main`, worktree limpio, sincronizado con `origin/main`, `.beads/issues.jsonl` fresco respecto a `bd`.

## Key Decisions

- Sin decisiones nuevas en esta sesión (solo orientación y cierre del run).

## Gotchas & Surprises

- La numeración visible de series es posicional (`idx+1`), no `series_order` crudo; documentado en `scripts/build.sh`.
- `microdancing-x6n.5` pide en su AC que el índice muestre el nombre de la serie en la tarjeta, pero esa etiqueta vive explícitamente en `microdancing-x6n.3` (deferred). Revisar si hay que mover ese criterio o promover la parte de etiqueta antes de arrancar x6n.5.
- `xdg`/sqlite recap de omp no existe en esta máquina; la orientación salió de git + bd + wai + notas de `.whisper`.

## What Took Longer Than Expected

- Nada relevante.

## Open Questions

- ¿x6n.5 se arranca moviendo la etiqueta de tarjeta a x6n.2/3 o se agrega dependencia x6n.5 ← x6n.3?
- x6n.6 espera decisión HITL sobre `drafts/` y `just publish`.

## Next Steps

1. `just ci` como verificación en vivo antes de tocar código (validación guardada es histórica).
2. Arrancar `microdancing-x6n.5` (P2, serie Resonant Coding en es/en) dentro de `wai pipeline start tdd-ro5 --topic="..."` — resolver antes el solapamiento con la etiqueta de índice de x6n.3.
3. Alternativas: `a82` (P1, auditoría manual navegador/lector de pantalla) y `5yk` (P2, cuenta Buttondown + secret + dominio) requieren entorno externo; `x6n.6` es decisión HITL.

## Context

### open_issues

```
○ microdancing-a82 P1 Verificar accesibilidad con navegador y lector de pantalla reales
○ microdancing-5yk P2 Configurar Buttondown y dominio de envío del newsletter
○ microdancing-x6n P2 [epic] Series de posts: agrupar posts que comparten un tema
├── ○ microdancing-x6n.5 P2 Publicar la serie Resonant Coding en es/en (frontmatter + README + llms.txt)
└── ○ microdancing-x6n.6 P3 Decidir que pasa con la receta just publish y el directorio drafts/
○ microdancing-837 P3 [bug] render_template sustituye en pasadas sucesivas (inyeccion de plantilla)
○ microdancing-8pp P3 series: extraer series_prepare a scripts/series.py cuando haya segundo consumidor
○ microdancing-dnr P3 docs: apply README front-door standard v0.4 (§5.1)
○ microdancing-hxu P3 [bug] just preview apunta a public/posts/... (ruta que el build no genera)
○ microdancing-py7 P3 [bug] series: una clave series: vacia se ignora en silencio
○ microdancing-xya P3 Auditar accesibilidad del sitio portfolio charly-vibes.github.io
```
