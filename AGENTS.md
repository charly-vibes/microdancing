<!-- WAI:START --># Workflow Tools

This project uses **wai** to track the *why* behind decisions — research,
reasoning, and design choices that shaped the code. Run `wai status` first
to orient yourself.

Detected workflow tools:
- **wai** — research, reasoning, and design decisions
- **beads** — issue tracking (tasks, bugs, dependencies). CLI command: **`bd`** (not `beads`)

> **CRITICAL**: Apply TDD and Tidy First throughout — not just when writing code:
> - **Planning/task creation**: each ticket should map to a red→green→refactor cycle; refactoring tasks must be separate tickets from feature tasks.
> - **Design**: define the test shape (inputs/outputs) before designing the implementation.
> - **Implementation**: write the failing test first, then make it pass, then tidy in a separate commit.

> **When beginning research or creating a ticket**: run `wai search "<topic>"` to check for existing patterns before writing new content.

## Quick Start

1. `wai sync` — ensure agent tools are projected
2. `wai status` — see active projects, phase, and suggestions
3. `bd ready` — find available work items

When context reaches ~40%: stop and tell the user — responses degrade past
this point. Recommend `wai close` then `/clear` to resume cleanly.
Do NOT skip `wai close` — it enables resume detection.

## Available Pipelines

| Pipeline | When to Use | Start |
|----------|-------------|-------|
| tdd-ro5 | Autonomous feature, bugfix, or refactor work where tests and review must gate progress | `wai pipeline start tdd-ro5 --topic=<topic>` |

> Pipeline steps may have gates that enforce artifact creation, review coverage, and oracle checks before advancement. Run `wai pipeline gates <name>` for details.
> **Before any edit**: run `wai pipeline current --json`; if a run is active for this project, resume it (`wai pipeline next`) rather than starting ad-hoc work.

## Autonomous Work Policy

Proceed without routine confirmation when the next step is clear.
Do not ask to continue, fix, or commit — just do it.

**Stop and ask** only when:
- Conflicting requirements or ambiguous intent
- Destructive actions (data loss, force-push, drop table)
- Credentials, secrets, or external services not yet authorized
- Unresolved test failures after two attempts
- Push, deploy, or release — always get explicit authorization
- Context approaching 40% — recommend `wai close` then `/clear`

## Detailed Instructions

Full workflow reference — session lifecycle, capturing work, command cheat
sheets, cross-tool sync, and PARA structure — lives in **`.wai/AGENTS.md`**.
Read it at the start of your first session or when you need detailed guidance.

Keep this managed block so `wai init` can refresh the instructions.


<!-- provenance: generator=wai version=2026.12.1 source=WAI sha=440445eb -->
<!-- WAI:END -->

# Contexto del Repositorio

Este es un repositorio para un blog estático que transforma Markdown a HTML.

## Estructura

```
.
├── content/
│   └── posts/          # Posts en Markdown
├── templates/          # Plantillas HTML
│   ├── post.html       # Plantilla para posts individuales
│   ├── index.html      # Plantilla para el índice
│   ├── metadata.yaml   # Metadatos globales del sitio
│   └── assets/         # CSS y recursos estáticos
├── public/             # Salida generada (no commitear)
├── scripts/
│   └── build.sh        # Script de build
├── .agents/
│   ├── commands/       # Comandos para agentes
│   └── personalidad.md # Estilo de escritura (NO PUBLICAR)
└── .github/
    └── workflows/      # GitHub Actions
```

## Build System

El blog usa `pandoc` para convertir Markdown a HTML. Los comandos principales están en el `justfile`:

- `just build` - Genera el sitio completo
- `just clean` - Limpia archivos generados
- `just serve` - Servidor local de desarrollo
- `just new <lang> <slug> [series] [order]` - Crea un nuevo post
- `just list [lang]` - Lista los posts de un idioma (o de ambos)

## Formato de Posts

Los posts viven en `content/posts/<lang>/` con nombre `<YYYY-MM-DD>-<slug>.md` (`<lang>` es `es` o `en`). Lo más simple es crearlos con el scaffold, que respeta el layout y valida el slug:

```bash
just new es mi-slug                       # content/posts/es/2026-01-25-mi-slug.md
just new en my-slug                       # content/posts/en/2026-01-25-my-slug.md
just new es mi-slug mi-serie 2            # opcional: series + series_order
```

Formato del archivo:

```markdown
---
title: "Título del Post"
date: YYYY-MM-DD
lang: es
---

# Título

Contenido en Markdown...
```

`series` / `series_order` se agregan con el scaffold cuando la serie tiene 2 o más partes (el build los valida).

## Comandos Disponibles

Los comandos para agentes están en `.agents/commands/` (symlinked a `.claude/commands/`):

- `/nuevo-post [tema]` - Crear un nuevo post
- `/revisar-post <archivo>` - Revisar un post existente
- `/actualizar-post <archivo>` - Actualizar un post

## Guía de Estilo

Ver `.agents/personalidad.md` para las guías de estilo y tono de escritura.

**IMPORTANTE**: El archivo `.agents/personalidad.md` contiene instrucciones privadas sobre el estilo de escritura y NO debe ser publicado ni incluido en el sitio generado.

## CI/CD

El sitio se despliega automáticamente a GitHub Pages cuando se hace push a `main`.

## Git & Workflow Discipline

- **Never use `git add -A`** — always stage specific files with explicit paths
- **Trabajo por ticket**: cada ticket corre dentro de `wai pipeline start tdd-ro5 --topic="<ticket>"`; el pipeline exige el test rojo, la revisión Rule-of-5 y el ledger antes de cerrar. No se implementa a mano fuera del pipeline.

<!-- BEGIN BEADS INTEGRATION v:1 profile:minimal hash:46cd31e7 -->
## Beads Issue Tracker

This project uses **bd (beads)** for issue tracking. Run `bd prime` to see full workflow context and commands.

### Quick Reference

```bash
bd ready              # Find available work
bd show <id>          # View issue details
bd update <id> --claim  # Claim work
bd close <id>         # Complete work
```

### Rules

- Use `bd` for ALL task tracking — do NOT use TodoWrite, TaskCreate, or markdown TODO lists
- Run `bd prime` for detailed command reference and session close protocol
- Use `bd remember` for persistent knowledge — do NOT use MEMORY.md files

**Architecture in one line:** issues live in a local Dolt DB; sync uses `refs/dolt/data` on your git remote; `.beads/issues.jsonl` is a passive export. See https://github.com/gastownhall/beads/blob/main/docs/core-concepts/sync-concepts.md for details and anti-patterns.

## Agent Context Profiles

The managed Beads block is task-tracking guidance, not permission to override repository, user, or orchestrator instructions.

- **Conservative (default)**: Use `bd` for task tracking. Do not run git commits, git pushes, or Dolt remote sync unless explicitly asked. At handoff, report changed files, validation, and suggested next commands.
- **Minimal**: Keep tool instruction files as pointers to `bd prime`; use the same conservative git policy unless active instructions say otherwise.
- **Team-maintainer**: Only when the repository explicitly opts in, agents may close beads, run quality gates, commit, and push as part of session close. A current "do not commit" or "do not push" instruction still wins.

## Session Completion

This protocol applies when ending a Beads implementation workflow. It is subordinate to explicit user, repository, and orchestrator instructions.

1. **File issues for remaining work** - Create beads for anything that needs follow-up
2. **Run quality gates** (if code changed) - Tests, linters, builds
3. **Update issue status** - Close finished work, update in-progress items
4. **Handle git/sync by active profile**:
   ```bash
   # Conservative/minimal/default: report status and proposed commands; wait for approval.
   git status

   # Team-maintainer opt-in only, unless current instructions forbid it:
   git pull --rebase
   bd dolt push
   git push
   git status
   ```
5. **Hand off** - Summarize changes, validation, issue status, and any blocked sync/commit/push step

**Critical rules:**
- Explicit user or orchestrator instructions override this Beads block.
- Do not commit or push without clear authority from the active profile or the current user request.
- If a required sync or push is blocked, stop and report the exact command and error.
<!-- END BEADS INTEGRATION -->

<!-- BEGIN BEADS CODEX SETUP: generated by bd setup codex -->
## Beads Issue Tracker

Use Beads (`bd`) for durable task tracking in repositories that include it. Use the `beads` skill at `.agents/skills/beads/SKILL.md` (project install) or `~/.agents/skills/beads/SKILL.md` (global install) for Beads workflow guidance, then use the `bd` CLI for issue operations.

### Quick Reference

```bash
bd ready                # Find available work
bd show <id>            # View issue details
bd update <id> --claim  # Claim work
bd close <id>           # Complete work
bd prime                # Refresh Beads context
```

### Rules

- Use `bd` for all task tracking; do not create markdown TODO lists.
- Run `bd prime` when Beads context is missing or stale. Codex 0.129.0+ can load Beads context automatically through native hooks; use `/hooks` to inspect or toggle them.
- Keep persistent project memory in Beads via `bd remember`; do not create ad hoc memory files.

**Architecture in one line:** issues live in a local Dolt DB; sync uses `refs/dolt/data` on your git remote; `.beads/issues.jsonl` is a passive export. See https://github.com/gastownhall/beads/blob/main/docs/core-concepts/sync-concepts.md for details and anti-patterns.
<!-- END BEADS CODEX SETUP -->

<!-- WAI:REFLECT:REF:START -->
## Accumulated Project Patterns

Project-specific conventions, gotchas, and architecture notes live in
`.wai/resources/reflections/`. Run `wai search "<topic>"` to retrieve relevant
context before starting research or creating tickets.

> **Before research or ticket creation**: always run `wai search "<topic>"` to
> check for known patterns. Do not rediscover what is already documented.


<!-- provenance: generator=wai version=2026.12.1 source=WAI:REFLECT:REF sha=af049eaf -->
<!-- WAI:REFLECT:REF:END -->
