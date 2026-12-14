---
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:refactor]
---

---
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:refactor]
---

REFACTOR x6n.4 (evaluación): el diff del run es de 3 piezas mínimas y cada una ya usa el patrón existente del repo — no hay duplicación nueva que extraer:

1. cat_host: se extrae UNA vez por feed (no por item) con sed; el patrón de saneo de site_url ya existía en build_feed (strip de / final).
2. cat_name: delega en series_title() existente (misma función que nav del post y páginas de serie — una sola fuente del nombre visible); el saneo de tab replica el que ya hacen title/summary en el mismo loop.
3. category: técnica series-nav (etiqueta completa como variable + newline inicial) reutilizada tal cual; sin condicionales en el template.

Alternativa descartada: refactor de los rows a un formato estructurado (asociativo por slug) — sobrediseño para un sexto campo tabular; los rows ya llevan 5 campos tabulares y el contrato de tabs está documentado en el comentario del loop.

Verificación: just test exit 0 y just ci exit 0 sobre el árbol actual (sin cambios de código en este paso; el pass-to-pass doble-build del paso green ya demostró byte-estabilidad fuera de los feeds).

