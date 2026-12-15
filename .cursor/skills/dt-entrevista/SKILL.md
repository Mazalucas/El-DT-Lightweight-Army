---
name: dt-entrevista
description: "[Rutina] Entender proyecto, objetivo y preferencias del operador. Use when /entrevista or brief desactualizado."
---

# dt-entrevista

## Antes de preguntar

Leé README, `package.json`, `docs/`, `vitals/charter/`, `marca.md`. Resumí en 3–5 líneas y pedí **¿Es así?** (botones: Sí / No, corregí / No entiendo, explicame qué es esto).

## Tres preguntas (botones cuando se pueda)

1. **Objetivo a 30 días** — una prioridad.
2. **Para quién** — usuario o cliente.
3. **Restricción principal** — tiempo, legal, stack, equipo.

Opcional: "¿Seguimos 2 minutos más?" → preferencias de voz (corto/detalle, cuándo preguntar).

## Guardar

- Personal → `vitals/ops/perfil-operador.yaml` (gitignored).
- Proyecto → `vitals/charter/proyecto.md` (versionado). Checkout oficial (gate 0/50): solo local (`proyecto.local.md`).

No inventes: lo no confirmado queda "a confirmar". Si el brief contradice el pedido actual, **cuestioná** (regla `01`).

## Retomar

Si hay archivo parcial, seguí donde quedó. `dt-doctor` avisa si el brief tiene >90 días.