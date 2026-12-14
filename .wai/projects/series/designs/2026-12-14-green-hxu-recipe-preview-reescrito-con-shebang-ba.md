---
tags: [pipeline-run:tdd-ro5-2026-12-14-microdancing-hxu-fix-just-preview-path-public-lang-posts, pipeline-step:green]
---

GREEN hxu: recipe preview reescrito con shebang bash: lang=$(basename $(dirname file)), slug=basename sin .md y sin prefijo YYYY-MM-DD- (espeja build.sh:370-372), target={{output_dir}}/${lang}/posts/${slug}.html; cadena xdg-open || open || echo intacta. Descubrimiento: el build emite <slug>.html SIN fecha (build.sh:371), asi que el fix corrige dos defectos del ticket (lang + fecha). Test lane: spawn verificado, Scaffold OK exit 0.
