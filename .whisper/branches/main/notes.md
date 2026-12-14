- 2026-11-29T13:22:10Z [id:169b60e6f7b99d615d57f791d5ca9849fb19ae45931bcf8810a5c4dd58ec3bf0] (#microdancing-accesibilidad-newsletter) Format: 1
  Timestamp: 2026-11-29T13:22:07Z
  Repo: /var/home/sasha/para/areas/dev/gh/charly/microdancing
  Remote: git@cv:charly-vibes/microdancing.git
  Branch: main
  HEAD: 18b8eef
  Session: 01a224a2-668a-7004-8748-b1cffeffd3c3
  Topic: microdancing-accesibilidad-newsletter
  Previous entry: none
  Task: Microdancing - cerrar la accesibilidad (WCAG 2.2 AA) y montar el pipeline de newsletter con Buttondown.
  
  Objective: dejar el blog con las correcciones de accesibilidad que pidio la auditoria del corpus (~/cotorreo, 10 conversaciones del 2026-11-27) y con el newsletter construible y enviable sin duplicados.
  
  Phase: commit (todo commiteado y pusheado; CI verde). Pendiente solo trabajo manual o externo.
  
  Current state: HEAD 18b8eef, worktree limpio. CI verde en los tres workflows: Deploy Blog, Accessibility audit (pa11y/axe, 0 errores en 6 URLs) y Newsletter. Sitio desplegado verificado (skip link, aria-current, :focus-visible, meta description, un solo h1, selector de idioma en la raiz).
  - scripts/test_a11y.sh: puerta estatica (h1 unico, skip link, landmarks, aria-current, tarjeta con solo el titulo como enlace, extractos limpios, contraste AA, sin posts obsoletos) mas un fixture que prueba que no se pierde prosa junto a un marcador.
  - scripts/post_summary.py: el resumen filtra por ELEMENTO (nav y marcadores), no por linea; ya no se pierde texto.
  - scripts/build.sh: build atomico (public.tmp y swap) y limpieza del extracto.
  - scripts/test_newsletter.sh + scripts/newsletter.py + send-newsletter.py: ledger durable en content/newsletter/sent.json (versionado), consulta a Buttondown antes de enviar, publish depende de prepare.
  
  Next action (exact): abrir microdancing-a82 y hacer la pasada manual que ningun proveedor pudo hacer: Lighthouse/axe en navegador real, recorrido con teclado y escuchar un post con NVDA o VoiceOver sobre https://charly-vibes.github.io/microdancing/. Despues, microdancing-5yk: cuenta Buttondown, secret BUTTONDOWN_API_KEY, SPF/DKIM/DMARC, enlace de baja y un envio de prueba a un correo propio.
  
  Decisions / constraints / authorization limits:
  - Nada se envia a suscriptores sin autorizacion humana: el envio exige workflow_dispatch con publish=true y el secret; el job prepare nunca envia.
  - La llamada a la API de Buttondown esta escrita segun su documentacion pero NO se ha ejecutado contra una cuenta real: tratar el primer envio como prueba y a un destinatario propio.
  - El job de pa11y audita un build servido en la raiz (BASE_PATH vacio), no las URLs de produccion bajo /microdancing (documentado en README).
  - La auditoria manual con lector de pantalla es el unico limite conocido que no cubre la automatizacion.
  
  Ticket ownership: microdancing-a82 (P1, abierto, con nota de park y punto de reanudacion) y microdancing-5yk (P2, abierto, idem). microdancing-xya (P3, auditoria del sitio portfolio) vive en otro repo: abrirlo alla. No hay tickets en progreso ni claims que liberar (branch main, ninguna claim in_progress).
  
  Validation: just ci en verde (test, test-a11y, test-newsletter, build) localmente y en CI. gh run list: Deploy Blog, Accessibility audit y Newsletter en success tras 18b8eef.
  
  Unresolved findings / blockers:
  - El export de .beads/issues.jsonl quedo PENDIENTE (las notas de park se escribieron despues del ultimo commit): bd export -o .beads/issues.jsonl y git add -f .beads/issues.jsonl y git commit en la proxima sesion.
  - El envio de prueba a Buttondown y la auditoria manual requieren cuentas o entorno que este entorno no tiene.
  
  References: README.md (secciones Accesibilidad y Newsletter), content/newsletter/README.md, .pa11yci.json, y los workflows en .github/workflows.
- 2026-11-30T02:27:30Z [id:a3c10fb95085512feda6beb575453b3b059ebd112f1a4506bf517a2acb631311] (#resume-microdancing-x6n) 2026-11-30T02:27:00Z [branch#resume-microdancing-x6n] Format: 1
  [branch]   Objective: darle al blog soporte de series de posts (agrupar posts que comparten un tema) con el stack actual y criterio boring standards.
  [branch]   Repo: cv/charly-vibes/microdancing · Branch: main · HEAD: 17c88a48546cef86ab75d450ffe0ccda93f52477 · Session: 01a2278d-eb8c-7004-8748-b1d071a591ec
  [branch]   Phase: commit (park). No hay trabajo en vuelo: el próximo ciclo arranca con un test rojo.
  [branch]   Current state: worktree limpio, 17c88a4 pusheado a origin/main (el hook pre-push corrió just ci en verde). No hay soporte de series implementado todavía; lo que hay son decisiones y tickets.
  [branch]   - Épica microdancing-x6n con 6 hijos: x6n.1 (bug: just new/list escriben fuera del glob del build, el scaffold nunca publica), x6n.2 (frontmatter series/series_order + validación + nav "Parte N de M" por idioma), x6n.3 (página de serie por idioma, deferred), x6n.4 (<category> de serie en el feed RSS, deferred), x6n.5 (publicar la serie real Resonant Coding, depends-on x6n.2), x6n.6 (decisión HITL sobre just publish/drafts).
  [branch]   - Issue-review (tracer-bullet Rule of 5) aplicado a los 11 issues: metadata.files, base_commit 83283e9, estimates, labels lane/complexity, "Acceptance Criteria (Meter)" con comando literal y puerta roja, pass-to-pass, anti-objetivos, "Origen" con los IDs del hallazgo. bd lint sin warnings.
  [branch]   Next action (exact): abrir microdancing-x6n.1, `bd update microdancing-x6n.1 --claim`, y arrancar `wai pipeline start tdd-ro5 --topic="fix just new scaffold"`: primero el test rojo scripts/test_scaffold.sh (el script no existe todavía), después el fix del justfile.
  [branch]   Decisions / constraints / authorization limits:
  [branch]   - Data model ya decidido, no se re-discute: `series` = id kebab-case compartido entre es/en; `series_order` = entero 1-based, obligatorio con 2+ partes; el build falla con mensaje explícito si falta o se duplica; conteo "N de M" y vecinos por idioma.
  [branch]   - i18n: claves `series-label` (aria-label) y `series-<id>` (título visible) en templates/metadata-{es,en}.yaml; copy "Parte N de M" / "Part N of M".
  [branch]   - La tarjeta del índice NO lleva enlace a la serie: scripts/test_a11y.sh exige 1 enlace por post-card y el README lo documenta.
  [branch]   - La página de serie reutiliza templates/index.html; el h1 pasa a variable {{page-h1}} (default site-title, oculto).
  [branch]   - Sin dependencias nuevas (bash + pandoc + python3). No relajar test_a11y.sh ni test_feed.sh. No tocar el output de los posts sin serie.
  [branch]   - just 1.59 no acepta flags GNU: los parámetros de `just new` son posicionales (`just new <lang> <slug> [series] [order]`).
  [branch]   - Push: el de 17c88a4 ya estaba autorizado; los siguientes requieren autorización explícita.
  [branch]   Ticket ownership: x6n (epic) y x6n.1 tienen nota de park con el punto de reanudación. Ningún ticket está claimed (bd list --status in_progress vacío), así que no hay claim que liberar. dnr, a82, 5yk y xya siguen abiertos con su propio punto de reanudación.
  [branch]   Validation: just ci en verde local (test RSS, test-a11y, test-newsletter, build) y de nuevo en el hook pre-push antes del push; bd lint sin warnings sobre los 11 issues.
  [branch]   Unresolved findings / blockers:
  [branch]   - Nada de x6n.1..x6n.5 implementado: la primera sesión fue investigación + review + tickets.
  [branch]   - La serie real (x6n.5) depende de que x6n.2 exista.
  [branch]   - x6n.3 y x6n.4 están diferidos a propósito hasta que haya una segunda parte publicada.
  [branch]   - x6n.6 espera una decisión del autor sobre el directorio drafts/ y la receta just publish.
  [branch]   Previous entry: none (tema nuevo).
- 2026-12-14T18:37:17Z [id:f794a3c80bcd09d3d12152c7a5f05bd0f7ae0129c1da0a1a08b6f8700a87c3c5] (#microdancing-series-epic) Format: 1
  2026-12-14T18:35:00Z [branch#microdancing-series-epic]
  Repo: cv/charly-vibes/microdancing · Branch: main · HEAD: 5a1e2b2 · Session: current
  
  Task: Completar la épica microdancing-x6n (series de posts: agrupar posts que comparten un tema).
  
  Objective: cerrar los 6 hijos de la épica (scaffold, frontmatter+nav, publicar la serie real, página de serie, category RSS, decisión drafts/publish) y dejar el sitio desplegado.
  
  Phase: commit (épica cerrada, pusheado, CI verde). Nada en vuelo.
  
  Current state: HEAD 5a1e2b2, worktree limpio, push ya hecho — main sincronizado con origin/main (0 commits de diferencia). CI remoto verde tras el push: Deploy Blog y Accessibility audit success (run 49358896768/784). Los 6 hijos de microdancing-x6n cerrados; la épica misma cerrada en bd. Cada ticket de hoy (x6n.5, x6n.3, x6n.4, x6n.6) corrió su propio pipeline tdd-ro5 completo (rojo→verde→refactor con testers distintos→RO5U pass 0 críticos/0 altos→ledger→ship-close aprobado) y terminó en un commit separado:
  - x6n.5 26c7125: frontmatter series/series_order en los 4 posts de Resonant Coding, etiqueta en tarjetas, llms.txt, README ## Series.
  - x6n.3 3f715a6: página de serie por idioma public/<lang>/series/<id>.html, template index parametrizado, pass-to-pass byte-idéntico.
  - x6n.4 bc34af7: <category> de serie en el feed RSS con domain del host, escape XML.
  - x6n.6 a68e03f: decisión HITL del autor (opción 2) — recetas publish/drafts eliminadas del justfile, flujo documentado en README.
  - 8e8d721: cierre de la épica en bd.
  
  Next action (exact): no hay próximo paso obligatorio de esta épica. Si se retoma trabajo en el repo: bd ready para ver los pendientes sueltos (no forman parte de esta épica): microdancing-a82 (P1, auditoría manual de accesibilidad con navegador/lector de pantalla real — requiere entorno que esta sesión no tiene), microdancing-5yk (P2, cuenta Buttondown + secret + dominio), y P3 chicos (837 render_template multi-pasada, 8pp extraer series_prepare a scripts/series.py, py7 series vacía ignorada en silencio, hxu just preview apunta a ruta que el build no genera, dnr README front-door standard). microdancing-xya vive en otro repo.
  
  Decisions / constraints / authorization limits:
  - x6n.6: decisión del autor registrada y ejecutada (opción 2, sin drafts/).
  - Push de los 12 commits de la sesión ya autorizado y ejecutado; cualquier push futuro requiere nueva autorización explícita.
  - a82 y 5yk siguen bloqueados por falta de entorno/cuenta real (navegador+lector de pantalla, cuenta Buttondown) — no son resolubles sin intervención humana directa.
  
  Ticket ownership: ningún ticket en progreso ni claimed en esta rama (bd list --status in_progress vacío). microdancing-x6n y sus 6 hijos cerrados. Pendientes abiertos: a82, 5yk, 837, 8pp, py7, hxu, dnr, xya (xya en otro repo).
  
  Validation: just ci exit 0 localmente en cada ticket y en el hook pre-push final (test-scaffold, test-series, build, + resto de suites); gh run list confirma Deploy Blog y Accessibility audit success tras el push.
  
  Unresolved findings / blockers: ninguno nuevo. .beads/issues.jsonl fresco (verificado con export + diff antes de cada commit).
  
  References: README.md (secciones Series, Borradores, RSS), llms.txt, .wai/projects/series/handoffs/2026-12-14-session-end.md (handoff detallado con tabla de commits).
  
  Previous entry: none (nuevo topic de cierre de épica; el topic anterior microdancing-accesibilidad-newsletter queda para ese tema separado).
