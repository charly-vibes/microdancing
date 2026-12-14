# microdancing

[![tracked with wai](https://img.shields.io/badge/tracked%20with-wai-blue)](https://github.com/charly-vibes/wai)

Blog

## Series

Los posts que comparten un tema se agrupan en **series** con dos claves de frontmatter:

```markdown
---
series: resonant-coding      # id kebab-case ^[a-z0-9]+(-[a-z0-9]+)*$, compartido entre es/en
series_order: 1              # entero >= 1; obligatorio cuando la serie tiene 2+ partes
---
```

- El título visible sale de la clave `series-<id>` en `templates/metadata-{es,en}.yaml`; si no existe, se deriva del id capitalizado (`resonant-coding` → `Resonant Coding`).
- Cada post muestra el bloque **"Parte N de M"** con enlaces a las partes vecinas, contadas **por idioma** (una serie publicada sólo en es muestra "Parte 1 de 1" en en).
- La numeración es **posicional** (orden de lectura), no el `series_order` crudo: los órdenes 1 y 3 se muestran como "Parte 1 de 2" y "Parte 2 de 2" — nunca "Parte 3 de 2". `series_order` sólo define el orden; no necesita ser contiguo.
- La tarjeta del índice muestra el nombre de la serie como texto plano (sin enlace: la única tarjeta con enlace sigue siendo el título).
- Cada serie tiene una **página por idioma** en `public/<lang>/series/<id>.html`: lista las partes en orden con el formato de tarjeta del índice, `<h1>` visible con el nombre de la serie y rutas relativas a su profundidad (`../../assets/`, `../posts/<slug>.html`).

El build **falla con mensaje explícito** (nombrando archivo y serie) si: el id no es kebab-case válido, falta `series_order` en una serie de 2+ partes, hay órdenes duplicados (1 y 01 cuentan como el mismo), o el orden no es un entero ≥ 1.

Verificación: `just test-series` (incluido en `just ci`), 12 secciones sobre builds aislados en directorio temporal.

---

## Borradores

No hay directorio `drafts/` ni receta de publicación: los borradores se escriben
directamente en `content/posts/<lang>/` (creados con `just new <lang> <slug>`,
que valida slug, idioma y serie) y permanecen fuera de `main` — en una rama o
PR abierto — hasta estar listos para publicar.

---

## RSS

El build genera un feed RSS 2.0 por idioma, sin dependencias extra (bash + pandoc + python3):

- `public/es/rss.xml` y `public/en/rss.xml` — feed por idioma
- `public/feed.xml` — copia del feed en español (raíz del sitio)

La plantilla del feed vive en `templates/rss.xml` (canal) y `templates/rss-item.xml`
(cada item).

Los posts que pertenecen a una serie llevan `<category domain="<host de site-url>">
Nombre de la serie</category>` (elemento estándar de RSS 2.0, escapado como XML);
los posts sin serie no llevan la etiqueta.

Configuración (en `templates/metadata-{es,en}.yaml`):

| Clave | Para qué sirve |
|-------|----------------|
| `site-title` | título del canal |
| `site-description` | descripción del canal |
| `site-url` | dominio absoluto del sitio (`https://charly-vibes.github.io`) |

El path base (`/microdancing`) sale de `BASE_PATH`, y `SITE_URL` como variable de
entorno pisa el `site-url` del metadata (útil para previews):

```bash
SITE_URL=http://localhost:8000 BASE_PATH="" just build
```

Los items se generan desde el front matter de cada post (`title`, `date`), con
`pubDate` en RFC 822 y un resumen en texto plano de las primeras ~40 palabras.
Cada página (índice y posts) incluye el link de descubrimiento
`<link rel="alternate" type="application/rss+xml">` y un link visible a "RSS" en
el nav.

### Contrato del feed

- **Es un feed de resumen**: el `description` son las primeras ~40 palabras en
  texto plano del post, no el contenido completo.
- **La fecha sale del front matter**: `date: YYYY-MM-DD` es obligatorio. Un post
  sin fecha o con una fecha imposible (por ejemplo `2026-02-30`) rompe el build
  con un mensaje explícito, en vez de publicar un item sin `pubDate`.
- **`site-url` tiene que apuntar al dominio real**: si renombrás el repo o
  cambiás de hosting, actualizá `site-url` en los dos `metadata-*.yaml`.

### Verificación

`just test` (necesita `python3`, que valida el XML con un parser real):

- XML bien formado, un item por post, links absolutos, `guid` = `link`,
  `pubDate` en RFC 822, links de descubrimiento presentes
- Casos límite: `&` y `<>` en títulos, tabuladores, posts sin prosa
- Errores: posts sin fecha o con fecha inválida deben fallar con mensaje claro

---

## Accesibilidad

El sitio se audita contra WCAG 2.2 AA con dos capas:

1. **Puerta bloqueante (local y CI)**: `just test-a11y` → `scripts/test_a11y.sh`
   construye el sitio en un directorio temporal y falla si algo se rompe.
2. **Auditoría advisor**: el workflow `.github/workflows/a11y.yml` corre
   `pa11y-ci` (axe) una vez por semana y en cada push a `main`. No bloquea el
   deploy; si el entorno no tiene Chromium, avisa y sigue.

Qué cubre la puerta estática:

- un solo `<h1>` por página (el H1 del post no se duplica con el de la plantilla)
- skip link al contenido, `<main id="main">`, `<nav>` con `aria-label`
- `aria-current="page"` en el enlace del idioma actual
- foco visible (`:focus-visible` con `outline`) y `prefers-reduced-motion`
- enlaces con nombre accesible: en las tarjetas del índice solo el título es
  enlace; los enlaces de sección (`1..8`) llevan `aria-label`
- `<meta name="description">` en todas las páginas y `<time datetime>` en las fechas
- extractos limpios: sin Markdown sin renderizar, sin la numeración de secciones
- contraste AA de los colores de acento (4.5:1 o más)
- la salida no arrastra posts borrados o renombrados (el build limpia `public/`)

La tabla de contraste vive en `templates/assets/style.css`: `--accent` se usa
dentro de las tarjetas y los enlaces sobre el fondo de página usan `--fg`,
porque el acento no alcanza 4.5:1 contra el azul.

### Qué no cubre la puerta

- El job de pa11y/axe corre contra un build servido en la raíz (`BASE_PATH=""`),
  no contra las URLs de producción bajo `/microdancing`: las reglas
  estructurales no dependen del path, pero las URLs desplegadas no se auditan.
- Nada de esto reemplaza la prueba con lector de pantalla: Lighthouse/axe en
  navegador real, recorrido con teclado y escuchar un post con NVDA o VoiceOver
  siguen pendientes (`microdancing-a82`).

### El build es atómico

`scripts/build.sh` construye en `public.tmp/` y solo cambia por `public/` si
todo salió bien: un build fallido no deja el sitio a medias ni conserva HTML de
posts que ya no existen.

---

## Newsletter

Las ediciones viven en `content/newsletter/*.md` y se envían con Buttondown
(API REST, plan gratuito). El pipeline separa tres etapas para no mandar nada
por accidente:

1. **Build**: `scripts/build-newsletter.py` convierte el Markdown a HTML.
2. **Preview**: `scripts/send-newsletter.py` sin `--publish` imprime el payload
   y no envía.
3. **Publish**: hace falta `--publish` **y** `BUTTONDOWN_API_KEY` en el entorno.

```bash
python3 scripts/send-newsletter.py content/newsletter/2026-12-04.md            # simular
python3 scripts/send-newsletter.py content/newsletter/2026-12-04.md --publish   # enviar
```

En GitHub Actions, el job `prepare` corre siempre (push o dispatch) y muestra
el payload **sin enviar**; el job `publish` depende de él (`needs: prepare`),
así que el preview y el envío salen del mismo run. El envío real es un
**despliegue manual** del workflow `newsletter.yml` (`workflow_dispatch` con
`edition` y `publish=true`). El secret `BUTTONDOWN_API_KEY` vive en *Settings →
Secrets and variables → Actions*.

### No se puede mandar dos veces

El registro de envíos es un archivo **versionado en el repo**:
`content/newsletter/sent.json`. El script aborta si la edición ya está ahí, y
el job `publish` lo commitea después de enviar (por eso el job necesita
`contents: write`). Como cinturón y tirantes, antes de enviar también se
pregunta a Buttondown si ya existe un email con ese asunto; si esa consulta
falla, se avisa y se sigue (la fuente de verdad es el ledger del repo).
Para trabajar localmente con otro ledger:
`NEWSLETTER_STATE_FILE=/tmp/sent.json scripts/send-newsletter.py ...`.

Pendiente de configurar la cuenta, el dominio de envío (SPF/DKIM/DMARC) y el
enlace de baja (`microdancing-5yk`).

---

## A note on authorship

All the code in this repository was generated by a large language model. This is not a confession, nor an apology. It's a fact, like the one that says water boils at a hundred degrees at sea level: neutral, technical, and with consequences one discovers later.

What the human did is what tends to happen before and after things come into existence: thinking. Reviewing requirements, arguing about edge cases, understanding what needs to be built and why, deciding how the system should behave when reality —which is capricious and does not read documentation— confronts it with situations nobody anticipated. The hours of planning, of design, of reading specifications until exhaustion dissolves the boundary between understanding and hallucination.

The LLM writes. The human knows what it should say.

There is a distinction, even if looking at the commit history makes it hard to find. The distinction is that a machine can produce correct code without understanding anything, the same way a calculator can solve an integral without knowing what time is. Understanding what that integral is *for*, whether it actually solves the problem, whether the problem was the right problem to begin with — that remains human territory. For now.

*[Leer en español](https://charly-vibes.github.io/charly-vibes/)*
