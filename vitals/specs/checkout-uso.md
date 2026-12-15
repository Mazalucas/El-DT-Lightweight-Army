# Uso del checkout — estante de partida

Fuente única para regla `02`, `/ordenar` y skills que escriben memoria. La barra de calidad (DOC-META-001) no cambia.

## Dónde leer `uso`

1. `vitals/charter/proyecto.local.md` (si existe)
2. Si no hay sección, `vitals/charter/proyecto.md`

Sección requerida:

```markdown
## Uso del checkout

uso: app
```

Valores: `app`, `asistente`, `proyecto`, `vida`, `a confirmar`.

Script: `ruby scripts/dt-brief.rb uso` (exit 1 si falta).

## Dónde escribir el brief

| `uso` | Checkout proyecto propio | Checkout oficial |
|-------|--------------------------|------------------|
| `app`, `proyecto` | `proyecto.md` | `proyecto.local.md` |
| `vida`, `asistente` | `proyecto.local.md` | `proyecto.local.md` |
| `a confirmar` | `proyecto.md` | `proyecto.local.md` |

## Estante de partida

| `uso` | Destino por defecto | Notas |
|-------|---------------------|-------|
| `app` | `docs/` en la capa que toque | Lo reusable del producto |
| `proyecto` | `docs/05_decisions/`, `04_architecture/` antes que guías | Cerebro de proyecto |
| `asistente` | `vitals/work/inbox/{id}/private/` | A `docs/` solo si lo piden |
| `vida` | `vitals/work/inbox/{id}/private/` | A `docs/` solo lo repetible, sin datos personales |
| `a confirmar` | Comportamiento histórico (matriz de `/ordenar`) | |

Si un lote contradice el `uso`, decirlo en una línea en el plan de archivo. No reorganizar solo.

Promover de `private/` al cuaderno versionado o a `docs/` requiere confirmación explícita.

## Primera vez

`/yo` pregunta el `uso` una sola vez si falta (antes que protecciones). Luego `/entrevista` lo muestra y permite cambiarlo.