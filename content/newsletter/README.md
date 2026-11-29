# Newsletter

Las ediciones viven acá como Markdown. Cada archivo es una edición con front
matter; el cuerpo se convierte a HTML para email con `scripts/build-newsletter.py`.

## Formato

```markdown
---
subject: "El asunto del email"
description: "Vista previa (opcional)"
lang: es
date: 2026-12-04
---

El cuerpo en Markdown.
```

El nombre del archivo es el id de la edición (`2026-12-04.md` → `2026-12-04`) y se
usa para evitar envíos duplicados.

## Flujo

```bash
# Simular: arma el HTML y muestra el payload, sin enviar nada
python3 scripts/send-newsletter.py content/newsletter/2026-12-04.md

# Enviar de verdad (necesita BUTTONDOWN_API_KEY en el entorno)
python3 scripts/send-newsletter.py content/newsletter/2026-12-04.md --publish
```

En GitHub Actions:

- El job `prepare` corre siempre (push o despiegue manual) y solo arma el
  HTML: imprime el payload y sube el artefacto, **nunca envía**.
- El job `publish` depende de `prepare` (`needs: prepare`) y solo corre con un
  **despliegue manual** del workflow (`workflow_dispatch` con `edition` y
  `publish=true`). El secret `BUTTONDOWN_API_KEY` vive en *Settings → Secrets
  and variables → Actions*.

## El registro de envíos

`content/newsletter/sent.json` lleva los ids ya enviados y está versionado en
el repo: el script aborta si la edición ya está en la lista, y el job
`publish` lo commitea después de enviar. Antes de enviar, el script también
pregunta a Buttondown si ya existe un email con ese asunto; si esa consulta
falla, avisa y sigue (el ledger del repo es la fuente de verdad).

Para usar otro ledger en local: `NEWSLETTER_STATE_FILE=/tmp/sent.json`.

## Antes de la primera edición

- [ ] Crear la cuenta en Buttondown y guardar `BUTTONDOWN_API_KEY` como secret.
- [ ] Confirmar el dominio de envío con SPF, DKIM y DMARC.
- [ ] Configurar el enlace de baja (unsubscribe) que exige Buttondown.
- [ ] Probar con un envío de prueba a tu propio correo.
