---
name: dt-guardrails
description: "[Rutina] Prender o apagar protecciones — no-verify, archivos locales, secretos. Use when /guardrails or tras /yo."
---

# dt-guardrails

**On / off** solamente. Los hooks del IDE están siempre registrados; apagado = permiten todo.

Script: `ruby scripts/dt-guardrails.rb status | panel | apply --phrase "…" | install-pre-commit`

- Checkout oficial: escribe solo `vitals/ops/guardrails.local.yaml`.
- Proyecto propio: `vitals/config/guardrails.yaml`.

## Tras `/yo` (una vez, Fácil primero)

Si `status` dice `off` y no hay `guardrails.local.yaml`, preguntá en **un mensaje**:

- **¿Activás las protecciones?** Sí (recomendado) / No / No entiendo, explicame qué es esto

La respuesta del usuario va tal cual a:

```bash
ruby scripts/dt-guardrails.rb apply --phrase "<respuesta>"
```

Si piden explicación: 2–3 líneas + ejemplo en el mismo mensaje, y repetí la pregunta.

## `/guardrails`

- `status` — línea `guardrails: on|off (local|proyecto)`.
- Pregunta la misma que `/yo` si no está claro qué quieren; `apply --phrase` para Sí/No.

Ver `docs/03_reference/guardrails.md`: qué cubre cada IDE y la red de CI.