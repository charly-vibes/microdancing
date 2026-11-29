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
