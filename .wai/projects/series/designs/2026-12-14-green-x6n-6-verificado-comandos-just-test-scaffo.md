---
tags: [pipeline-run:tdd-ro5-2026-12-14-decidir-drafts-y-just-publish, pipeline-step:green]
---

GREEN x6n.6 verificado. Comandos: just test-scaffold -> 'Scaffold OK' (seccion 8 nueva en verde); just --list sin publish ni drafts (SIN_PUBLISH_DRAFTS); just --summary OK (justfile valido, 19 recetas restantes); just ci exit 0 (7 suites). Cambios: justfile sin las recetas publish y drafts (unicas referencias a drafts/ del repo, sin lapida — el historial de git registra la decision); README seccion '## Borradores' nueva despues de ## Series: sin drafts/ ni receta de publicacion, los borradores se escriben directo en content/posts/<lang>/ con just new y viven en una rama o PR abierto hasta estar listos. Pass-to-pass: ninguna otra receta cambió; build.sh/templates/content intactos.
