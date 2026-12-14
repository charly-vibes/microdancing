---
reviews: 2026-12-14-green-x6n-5-1-build-index-imprime-p-class-ser.md
verdict: pass
severity: {critical: 0, high: 0, medium: 1, low: 3}
tags: [pipeline-run:tdd-ro5-2026-12-14-publicar-serie-resonant-coding, pipeline-step:fix-review]
---

RO5U x6n.5 (5 pasadas sobre diff completo de 11 archivos, +105/-9).

C1 crítico: ninguno. H (high): ninguno — el escape de la etiqueta comparte
html_escape con title/summary, pass-to-pass fijado por tests (secciones 3/5/13:
HTML sin serie byte-idéntico, escapado exacto 'Serie &amp; &lt;Demo&gt;'),
feeds con 0 menciones de series, test_a11y verde (1 enlace por tarjeta).

M1 (medio, corregido): .series-tag margin-top -0.75rem está acoplado al
margin-bottom 1rem de .post-card .date; se documentó la dependencia con
comentario en style.css para no romperla por accidente (no se cambió el valor:
margen independiente pierde el acomodado visual y el sitio no tiene preview
automatizado).

L1 (bajo, aceptado): la aserción grep -Fxq 'Demo Serie' de la sección 12 podría
dar falso positivo si un h2/summary del fixture fuera exactamente 'Demo Serie' —
los fixtures son controlados ('Contenido.'), riesgo nulo en práctica.

L2 (bajo, aceptado): card_info y la sección 12 dependen del orden de secciones
(reusan D1/D2/D3), igual que la sección 2 existente reutiliza D1 — estilo del
archivo.

L3 (bajo, aceptado): llms.txt repite la descripción de la serie en la intro y en
la sección; redundante pero inofensivo para consumo por LLM.

Verificación post-fix: just test-series OK, just ci exit 0 (corrido tras el
comentario CSS; sin cambio de comportamiento).

