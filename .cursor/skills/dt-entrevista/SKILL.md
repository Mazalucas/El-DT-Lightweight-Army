---
name: dt-entrevista
description: "[Rutina] Entender proyecto, objetivo y preferencias del operador. Use when /entrevista or brief desactualizado."
---

# dt-entrevista

Spec de estantes: [`vitals/specs/checkout-uso.md`](../../../vitals/specs/checkout-uso.md).

## Antes de preguntar

Leé README, `package.json`, `docs/`, brief (`ruby scripts/dt-brief.rb uso`; local primero), `marca.md`. Resumí en 3–5 líneas y pedí **¿Es así?** (botones: Sí / No, corregí / No entiendo, explicame qué es esto).

## Preguntas (botones cuando se pueda)

0. **Uso del checkout** — mostrar el valor actual (`app` | `asistente` | `proyecto` | `vida` | `a confirmar`) y permitir cambiarlo. Misma escala que en `/yo` (1 app, 2 asistente, 3 proyecto, 4 vida). Al guardar: `ruby scripts/dt-brief.rb set-uso <valor>`.
   - Si pasa a `vida` o `asistente` (o es checkout oficial): el brief vive en `vitals/charter/proyecto.local.md`. Si antes estaba en `proyecto.md` versionado, copiá con la lógica del script y **avisá** que lo ya publicado en Git sigue en el historial.
1. **Objetivo a 30 días** — una prioridad.
2. **Para quién** — usuario o cliente.
3. **Restricción principal** — tiempo, legal, stack, equipo.

Opcional: "¿Seguimos 2 minutos más?" → preferencias de voz (corto/detalle, cuándo preguntar).

## Guardar

- Personal → `vitals/ops/perfil-operador.yaml` (gitignored).
- Proyecto → según `uso` y [checkout-uso.md](../../../vitals/specs/checkout-uso.md). Checkout oficial (gate 0/50): siempre `proyecto.local.md`.

No inventes: lo no confirmado queda "a confirmar". Si el brief contradice el pedido actual, **cuestioná** (regla `01`).

## Retomar

Si hay archivo parcial, seguí donde quedó. `dt-doctor` avisa si el brief tiene >90 días o falta `uso`. `/yo` solo pregunta el uso la primera vez; acá se revisa y se cambia.