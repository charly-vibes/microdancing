---
tags: [pipeline-run:tdd-ro5-2026-12-09-fix-just-new-scaffold, pipeline-step:red]
---

RED: command='just test-scaffold' -> exit 1. Falla esperada: 'justfile does not contain recipe probe' porque new solo acepta 1 parametro (new slug), no la forma posicional new <lang> <slug> [series] [order]. Evidencia del bug de fondo, reproducible aislado con CONTENT_DIR=<tmp>/content/posts y OUTPUT_DIR=<tmp>/public: 'just new probe' crea <tmp>/content/posts/probe.md (fuera de content/posts/<lang>/), 'just build' genera 3 html (2 indices + redirect raiz) y CERO posts, y 'just list' muestra el huerfano. No hay setup breakage: el fixture temporal queda fuera del repo y git status content/ sigue limpio. Agregado en este paso: scripts/test_scaffold.sh (nuevo), receta test-scaffold y content_dir := env_var_or_default(CONTENT_DIR,...) en el justfile (scaffolding del test), y test-scaffold dentro de 'ci' para que el oraculo tests-pass lo cubra.
