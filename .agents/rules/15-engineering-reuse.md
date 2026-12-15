---
description: OBLIGATORIO al escribir o modificar código — discover before create, sección Qué reutilicé
globs: "**/*.ts, **/*.tsx, **/*.js, **/*.jsx, **/*.py, **/*.go, **/src/**"
alwaysApply: false
---

# Ingeniería reuse-first

Carga automática con globs de código en manifest. Detalle: `docs/03_reference/engineering-reuse-default.md` (`DOC-REF-006`) · skill `.cursor/skills/engineering-reuse/SKILL.md`.

## Cuándo aplica

Al **proponer, escribir o modificar código ejecutable** (backend, frontend, infra, tests, Remotion). No aplica a PRD/copy puro, docs narrativos, pulse del framework.

## Jerarquía (orden estricto)

1. Extender **código existente** del repo
2. Design system / librería ya adoptada
3. Primitivas del framework
4. **Crear nuevo** — solo sin alternativa razonable; documentar por qué

## Pipeline

```text
Mapear → Reutilizar → Extender → Crear
```

Discover before create · diff mínimo · YAGNI · un concepto, un módulo (no `utils2`, `*-v2` paralelos).

## Search-first (antes de crear)

1. ¿Existe en el repo? (`rg`, imports, tests).
2. ¿Hay paquete, MCP o skill del DT? → matriz **Adoptar · Extender · Componer · Construir**.
3. Instalar externo → skill `dt-revisar-instalacion` primero.

Discover pide **hechos** (quién importa el módulo, tests que cubren, cita textual del usuario), no autoevaluación.

## No relajar controles (sin OK explícito del usuario)

Prohibido: editar configs de lint/tipos/cobertura; `eslint-disable`, `@ts-ignore`, `# type: ignore`, `noqa`; `any` nuevo para callar; `.skip`/`.only`; snapshots sin revisar; `catch` vacío; `--no-verify`; bajar `firestore.rules`/CORS.

Si hace falta: pedir OK · línea en entrega: "Relajé X en Y porque Z; revertir: W".

## Prohibiciones

Duplicar helpers/validators/UI/CI stages con la misma responsabilidad; copiar-pegar entre capas; clonar composiciones Remotion enteras.

## Entregable (código)

```markdown
## Qué reutilicé
- [artefacto] — [cómo se extendió]

## Qué creé y por qué
- [módulo] — [motivo]  (o N/A si todo extendido)
```

## Delegación

Agentes de código: `arquitecto`, `frontend`, `devops`, `qa`, `remotion-producer` — incluir bloque reuse (ver `03-catalogo-subagentes`).
