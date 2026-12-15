---
id: DOC-REF-020
title: Guardrails DT
type: reference
status: canonical
owner: dt-platform
created: 2026-12-15
updated: 2026-12-15
tags: [security, guardrails, ecc]
domain: [reference]
summary: Protecciones on/off — G1–G5, hooks en Cursor/Claude Code, pre-commit en todos los IDE.
related: [DOC-OV-011]
priority: high
source_of_truth: true
review_cycle_days: 90
---

# Guardrails DT

Implementación propia: `scripts/dt-guardrails.rb`. Una sola pregunta al usuario: **¿Activás las protecciones?** (Sí / No / No entiendo).

## Interruptor

- `profile: "off"` | `"on"` en `vitals/config/guardrails.yaml` (proyecto) o `vitals/ops/guardrails.local.yaml` (checkout oficial o override local).
- Comandos: `/guardrails` · `ruby scripts/dt-guardrails.rb status | apply --phrase "…"`.

Hooks del IDE **siempre registrados**; con `off` responden permitir sin evaluar.

## Qué cubre cada IDE

| Capa | Cursor / Claude Code | Antigravity, Codex, Copilot |
|------|----------------------|-----------------------------|
| G1 `--no-verify` | Hook antes del shell | Regla escrita |
| G5 destructivos | Hook (`ask`) | Regla escrita |
| G2 locales, G4 secretos, G3 aviso configs | `git pre-commit` | Igual |
| Red CI | `dt-doctor` `tracked-local` + H4 | Igual |

Antigravity no tiene hook de shell en este repo: la red de CI frena si un archivo local quedó versionado.

## G1–G5 (modos fijos con `on`)

| ID | Qué | Efecto |
|----|-----|--------|
| G1 | `--no-verify` (también abreviado), `commit -n`, `HUSKY=0`, `core.hooksPath` | Frena |
| G2 | `.env`, ops locales, lista publish en checkout oficial | Frena en commit |
| G3 | `tsconfig*.json`, eslint, etc. | Avisa en commit |
| G4 | OpenAI/AWS/GitHub/Stripe/Slack, llaves PEM y `private_key` en JSON (ver `SECRET_PATTERNS`) | Frena en commit |
| G5 | `rm -rf` fuera de salidas seguras, push --force/`--delete`/`+refspec`, reset --hard, `checkout -- .`, `restore .`, `stash clear`, `find -delete`, `DROP`/`TRUNCATE` con cliente SQL, firebase sin `--only` | Pregunta (hook) |

G1/G2/G4 siguen activos en `/fast-lane`.

**Límites conocidos**

- G1 y G5 leen el texto del comando (incluye `bash -c`, `eval` y `$(…)` con tope de profundidad). No ven alias ni scripts ya guardados en archivos del repo.
- Editar `vitals/config/guardrails.yaml` a mano no pasa por el hook de shell; el doctor en CI no depende del interruptor local.
- G4 no busca `AIza…` (claves web de Firebase suelen ser públicas en build). Otros formatos raros pueden quedar fuera de `SECRET_PATTERNS`.
- La red de fondo: **`git pre-commit`** (G2–G4, renombres incluidos), **`pre-commit: instalado`** en `status` / doctor, y CI (`tracked-local`, higiene H4).

## Tests

`./scripts/test-dt-guardrails.sh` — regresión de G1/G5 y pre-commit.