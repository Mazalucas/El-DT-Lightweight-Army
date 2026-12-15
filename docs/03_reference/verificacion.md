---
id: DOC-REF-021
title: Verificación de cambios
type: reference
status: canonical
owner: dt-platform
created: 2026-12-15
updated: 2026-12-15
tags: [qa, verification]
domain: [reference]
summary: Ciclo /listo antes de cerrar cambios; una línea al usuario; detalle si FAIL.
related: [DOC-REF-020]
priority: high
source_of_truth: true
review_cycle_days: 90
---

# Verificación de cambios

Ciclo antes de declarar listo un cambio. Procedimiento: `.cursor/skills/qa/references/verification-loop.md`.

## Command

`/listo` — una línea al usuario; detalle si FAIL.

## Reglas

No decir "pasa" sin comando y exit code. `/listo` escribe `vitals/ops/verification-last.yaml` con `diff_hash` (ver `verification-loop.md`). `/guardar` reutiliza solo si `result: ok` y el hash coincide.

## No relajar

Ver reglas `15-engineering-reuse` y `30-testing`; fase 5 del ciclo grep en el diff.