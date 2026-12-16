# Scripts — El DT

| Script | Uso |
|--------|-----|
| [dt-install.sh](dt-install.sh) / [dt-install.ps1](dt-install.ps1) | Toolchain macOS y Windows. Perfil base: git, Ruby, `gh`, Node, Python. Si Homebrew o winget fallan, sigue con Command Line Tools, zip o tarball. `--atelier` / `-Atelier` y `--video` / `-Video` son opcionales (`--full` / `-Full` pide los dos). Lista de ids: [dt-toolchain.list](dt-toolchain.list). Guía: `DOC-GUIDE-018` |
| [dt-doctor.sh](dt-doctor.sh) | **Verificador read-only del orden** (frontmatter, enlaces, catálogo, paridad multi-IDE, pulse). Motor del loop de orden continuo. Exit 0 = verde |
| [dt-publish-gate.sh](dt-publish-gate.sh) | Antes de `/guardar` o de un push: ¿este checkout puede publicar, y a qué remoto? Exit 30/40 = parar, sin pedir acceso al DT |
| [dt-agent.sh](dt-agent.sh) | Miembros agente e inbox: `register`, `login`, `activate`, `members`, `inbox`, `sent`, `send` (`--to` broadcast), `claim`/`done`/`decline`, `park`/`resume`, `escalate`, `cancel` (`cancelled`), `ack --fyi`, `sync` (sin bump), `archive`. `--on-behalf` del owner. `vitals/specs/agent-inbox.md` |
| [test-dt-agent.sh](test-dt-agent.sh) | Tests: `dt-agent` rechaza lo que el contrato prohíbe (autoactivación, duplicados, topes, estados ajenos) |
| [dt-brief.rb](dt-brief.rb) | Lee/escribe `uso` del checkout en `vitals/charter/` (local primero). Spec: `vitals/specs/checkout-uso.md` |
| [test-dt-brief.sh](test-dt-brief.sh) | Tests: `missing-uso`, `set-uso` y brief local en checkout oficial (repo temporal) |
| [dt-oficial.sh](dt-oficial.sh) | `/oficial` — marcar, apagar o inspeccionar el checkout que publica al DT (`activate`, `off`, `install-hook`) |
| [sync-ide.sh](sync-ide.sh) | **Emisor único multi-IDE**: recorre `vitals/config/ide-targets.yaml` y emite reglas, skills, commands (Claude) y punteros (CLAUDE.md, Copilot, …) desde fuentes canónicas |
| [sync-catalog.rb](sync-catalog.rb) | Deriva `docs/99_meta/catalog.yaml` del frontmatter. `--check` ignora la fecha `updated` (hay drift solo si cambia el listado). `--next <DOMINIO>` da el próximo ID libre |
| [sync-commands-from-meta.sh](sync-commands-from-meta.sh) | YAML → `.cursor/commands/` + `.agents/workflows/` |
| [sync-skills-parity.sh](sync-skills-parity.sh) | Solo `.agents/skills/`. Para todos los IDE usá `sync-ide.sh` o `/skills` |
| [audit-skills.rb](audit-skills.rb) | Contrato de skills (frontmatter y commands) |
| [atelier-detect.sh](atelier-detect.sh) | Anti-slop determinístico (Impeccable CLI, 44+ reglas) sobre archivos o URLs |
| [dt-design-select.rb](dt-design-select.rb) | Selección de estilo/sistema Atelier según brief (motor de `/atelier select`) |
| [project-version.rb](project-version.rb) | Motor de aislamiento product vs DT (`resolve`, `guard`, `doctor`) |
| [project-bump-version.sh](project-bump-version.sh) | Incrementa `VERSION` (aborta en consumer si todavía es la del DT) |
| [project-sync-version.sh](project-sync-version.sh) | Propaga `VERSION` al producto; en consumer no escribe `framework_version` |
| [dt-publish-github-release.sh](dt-publish-github-release.sh) | Publica en GitHub Releases la entrada de `CHANGELOG.md` del tag ya pusheado |
| [test-project-version-isolation.sh](test-project-version-isolation.sh) | Tests: el semver del DT no puede aterrizar en la app |
| [test-ruby-utf8-locale.sh](test-ruby-utf8-locale.sh) | Tests: los scripts Ruby sobreviven `LANG=C` (Claude Code / CI) |
| [lib/force_utf8.sh](lib/force_utf8.sh) / [lib/force_utf8.rb](lib/force_utf8.rb) | Candado UTF-8 para entrypoints Ruby (`RUBYOPT=-EUTF-8:UTF-8`) |
| [dt-context-profile.rb](dt-context-profile.rb) | `/dt-config` — perfil local de reglas siempre activas. No va a Git |
| [dt-modos.rb](dt-modos.rb) | `/aprender`, `/aprendizajes` y panel **Para la próxima**. No va a Git |

Upstream DT (`/actualizar` Fase B, `/actualizar-dt`): instrucciones en **Markdown** — skills `git-actualizar` y `dt-actualizar` + `vitals/specs/dt-upstream-config.md`. **Sin scripts Ruby de sync.**

## Flujo al agregar un command

1. Entrada en **`vitals/config/commands-meta.yaml`**.
2. Si lleva lógica larga: un solo archivo canónico (`command_path` o `workflow_path`); el sync replica al otro IDE.
3. Si lleva skill: carpeta en **`.cursor/skills/<nombre>/`** y corré `/skills` (o `./scripts/sync-ide.sh`).
4. `./scripts/sync-commands-from-meta.sh`

## Flujo al editar una regla

1. Editá el cuerpo en **`vitals/specs/rule-bodies/<stem>.body.md`** (fuente única).
2. Metadata (description, globs, alwaysApply) en **`vitals/config/rules-manifest.yaml`**.
3. `./scripts/sync-ide.sh` → emite a Cursor, Antigravity, Claude (y punteros Codex/Copilot).

## Flujo al agregar un IDE

1. Entrada en **`vitals/config/ide-targets.yaml`** (`enabled: true`).
2. `./scripts/sync-ide.sh`.

## Verificación (orden)

```bash
./scripts/dt-doctor.sh           # todo el orden
./scripts/sync-ide.sh --check    # solo paridad multi-IDE
./scripts/sync-commands-from-meta.sh --check
ruby scripts/sync-catalog.rb --check
./scripts/test-ruby-utf8-locale.sh
```
