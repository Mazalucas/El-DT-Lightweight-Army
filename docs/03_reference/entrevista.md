---
id: DOC-REF-022
title: Entrevista de contexto
type: reference
status: canonical
owner: dt-platform
created: 2026-12-15
updated: 2026-12-15
tags: [onboarding, context, checkout-uso]
domain: [reference]
summary: Command /entrevista, uso del checkout y artefactos proyecto.md y perfil-operador.yaml.
related: [DOC-REF-021]
priority: medium
source_of_truth: true
review_cycle_days: 90
---

# Entrevista de contexto

Command `/entrevista` · skill `dt-entrevista`.

## Artefactos

- `vitals/charter/proyecto.md` — brief de proyecto (versionado cuando `uso` es `app` o `proyecto`)
- `vitals/charter/proyecto.local.md` — brief local (`uso` vida/asistente o checkout oficial)
- `vitals/ops/perfil-operador.yaml` — personal (local)

Spec de estantes: [`vitals/specs/checkout-uso.md`](../../vitals/specs/checkout-uso.md).

## Uso

`/yo` pregunta el **uso del checkout** una sola vez si falta (antes que protecciones). Luego `/entrevista` lo muestra y permite cambiarlo junto con objetivo, audiencia y restricción.

`dt-doctor` avisa si falta `uso` o si el brief tiene >90 días sin actualizar.

`ruby scripts/dt-brief.rb uso` — lectura para agentes.