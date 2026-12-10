# First-run checklist — dt-setup

Usar en **modo first-run** (`/bienvenida` o primera vez). Solo lectura de archivos y comandos de diagnóstico; **no** correr sync ni `dt-doctor` salvo drift evidente y petición explícita de repair.

## 1. Git root

- Si existe `vitals/workspace.yaml` → respetar multi-proyecto (regla `05-multi-project-git`).
- Si no → raíz del repo clonado.

## 2. Archivos obligatorios (leer paths)

| Path | Propósito |
|------|-----------|
| `AGENTS.md` | Puerta de entrada IA |
| `VERSION` | Versión del template DT |
| `.cursor/rules/00-orquestador-core.mdc` | Orquestador Cursor |
| `.cursor/skills/dt-session/SKILL.md` | `/yo` |
| `.cursor/skills/git-actualizar/SKILL.md` | `/actualizar` |
| `.cursor/skills/git-guardar/SKILL.md` | `/guardar` |
| `.cursor/skills/dt-setup/SKILL.md` | Este skill |

## 3. Targets enabled (`vitals/config/ide-targets.yaml`)

Verificar presencia según cada target con `enabled: true`:

| Target | Paths mínimos |
|--------|----------------|
| cursor | `.cursor/rules/`, `.cursor/commands/`, `.cursor/skills/` |
| antigravity | `.antigravity/rules.md`, `.agents/rules/`, `.agents/workflows/`, `.agents/skills/` |
| claude | `CLAUDE.md`, `.claude/rules/`, `.claude/skills/` |
| codex | `AGENTS.md`, `.agents/skills/` |
| copilot | `.github/copilot-instructions.md` |

## 4. Git (diagnóstico)

```bash
git --version
git remote -v
```

- Si `git` no está instalado → no lo instales acá. La pregunta de toolchain del guion ofrece `./scripts/dt-install.sh` (macOS) o `dt-install.ps1` (Windows). Sin un sí, no corras el script.
- Si no hay `origin` → puede ser repo post-`/bootstrap`; explicar que Fase A de `/actualizar` sincroniza el producto.
- **dt-upstream:** si el control de publicación sale **30** o **40**, registrar **consumidor** (skill `dt-setup`), sin preguntar el camino. Copiar `vitals/config/dt-upstream.example.md` si falta config. El `mode: canonical` que trae el clone es la plantilla publicada: no lo uses para ofrecer «mantener el DT». `mode: canonical` no autoriza el push. Control **0** o **50**: no reescribas ese archivo.
- Instalar el freno de push: `./scripts/dt-oficial.sh install-hook`. No activa `/oficial`. Frena un push al remoto oficial si esta carpeta no pasó por `/oficial`. No corras `activate`. Si no hay Ruby, seguí igual: `/guardar` corre el mismo gate y corta el push.
- Estado local opcional: `vitals/ops/dt-upstream-state.md` (desde `.example.md`, gitignored).

## 5. Drift evidente (opcional → sugerir modo repair)

Señales de que hace falta `/setup` repair:

- Faltan paths de la tabla §2 o §3.
- Usuario reporta que rules/commands no cargan tras pull grande.

## 6. Cierre obligatorio

- Seguir el guion de [`welcome-message.md`](welcome-message.md): un mensaje por paso, esperando la respuesta.
- El checklist no se muestra salvo que falle (mensaje M0-B).

## Troubleshooting plain

| Problema | Qué decir |
|----------|-----------|
| Falta un archivo del checklist | "El clone parece incompleto. Volvé a clonar o pedí ayuda al equipo." |
| Git no instalado | "Para guardar y actualizar hace falta Git. En la charla te pregunto si lo instalo con el script del DT." |
| Quieren editar rules | "Editá fuentes en `vitals/specs/rule-bodies/` o `.cursor/skills/` — no espejos generados a mano." |
