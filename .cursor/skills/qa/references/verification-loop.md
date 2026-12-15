# Ciclo de verificación (DT)

Procedimiento antes de declarar un cambio listo. Al usuario: **una línea** (`Verificado: build ok, tipos ok, 42/42 tests, lint N/A`). Detalle por fase solo si hubo FAIL o lo pidió.

## Tamaños

| Tamaño | Cuándo | Fases |
|--------|--------|-------|
| docs | Solo `docs/`, reglas, skills sin código app | 0, 5, 6, 7 |
| chico | Pocos archivos, sin lógica crítica | 0, 4, 5, 6, 7, 8 |
| grande | Features, refactors, backend/frontend | todas |

## Fases

0. **Toolchain** — `qa/references/toolchain.md`. N/A con motivo si no hay script.
1. **Build** — `npm run build` / equivalente. FAIL → parar.
2. **Tipos** — `tsc --noEmit`, `pyright`, `mypy`.
3. **Lint** — config del repo; **no relajar** reglas (`15`, `30`).
4. **Tests** — suite o scope reducido (decir por qué). Bugfix: test rojo → verde.
5. **Diff limpio** — grep en diff: secretos, debug logs, relajaciones (`eslint-disable`, `@ts-ignore`, `.skip`, `.only`, `any` nuevo).
6. **Diff vs pedido** — fuera de alcance; reuse; quién importa símbolos tocados (hechos, no "¿estoy seguro?").
7. **Cierre DT** — si tocaste normativa DT: `dt-doctor` ok. Comportamiento nuevo → doc actualizada.
8. **Informe** — una línea/fase: comando, exit, PASS|FAIL|N/A. Global PASS solo sin FAIL.

## Reglas

- Prohibido "pasa" / "funciona" sin comando y exit code.
- FAIL: arreglar o entregar declarado.

## Build rojo (fase 1)

Diff mínimo para volver a verde; no refactor de arquitectura (idea ECC build-error-resolver).

## Reuso en `/guardar`

Al terminar `/listo` con PASS global, escribí `vitals/ops/verification-last.yaml` (local, gitignored):

```yaml
at: "2026-12-15T12:00:00+01:00"
result: ok   # o fail
checks:
  - "build ok"
  - "tests 42/42"
diff_hash: "<sha256 hex>"
```

`diff_hash` = SHA-256 del contenido siguiente (una sola cadena):

```bash
{
  git -C "$(git rev-parse --show-toplevel)" diff HEAD
  git -C "$(git rev-parse --show-toplevel)" ls-files --others --exclude-standard
} | shasum -a 256 | awk '{print $1}'
```

`/guardar` reutiliza el informe solo si `result: ok` y el `diff_hash` coincide con el de ahora.