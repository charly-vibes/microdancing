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

- Un push que toque `content/newsletter/` solo **prepara** la edición (build +
  simulacro) y sube el HTML como artefacto. Nunca manda.
- El envío real se hace con **despliegue manual** del workflow `newsletter.yml`
  (`workflow_dispatch` con `edition` y `publish=true`). El secret
  `BUTTONDOWN_API_KEY` vive en *Settings → Secrets and variables → Actions*.

## Antes de la primera edición

- [ ] Crear la cuenta en Buttondown y guardar `BUTTONDOWN_API_KEY` como secret.
- [ ] Confirmar el dominio de envío con SPF, DKIM y DMARC.
- [ ] Configurar el enlace de baja (unsubscribe) que exige Buttondown.
- [ ] Probar con un envío de prueba a tu propio correo.
