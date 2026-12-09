# Nuevo Post

Crea un nuevo post para el blog.

## Instrucciones

1. Lee el archivo `.agents/personalidad.md` para entender el estilo y tono de escritura
2. Pregunta al usuario sobre el tema del post si no se especifica en $ARGUMENTS
3. Crea el post con el scaffold (nunca a mano): `just new <es|en> <slug> [serie] [orden]`.
   Escribe en `content/posts/<lang>/<YYYY-MM-DD>-<slug>.md` y valida el slug (kebab-case).
4. El scaffold ya escribe el frontmatter (`title`, `date`, `lang`); ajustá el `title` a un
   título real y agregá `series`/`series_order` si el post es parte de una serie.
5. Escribe el contenido siguiendo las guías de estilo en `.agents/personalidad.md`
6. Usa el comando `just build` para verificar que el post se genera correctamente

## Formato del archivo

```markdown
---
title: "Título del Post"
date: YYYY-MM-DD
lang: es
---

# Título del Post

Contenido...
```

## Argumentos

$ARGUMENTS - Tema o título del post (opcional)
