---
id: DOC-DESIGN-002
title: Ficha de marca del proyecto
type: reference
status: canonical
owner: dt-platform
created: 2026-12-10
updated: 2026-12-10
tags:
  - design
  - brand
  - reference
summary: Dónde vive la marca que brand guardian defiende, y qué pasa la primera vez que no hay ficha.
related:
  - DOC-DESIGN-001
  - DOC-GUIDE-005
keywords:
  - marca
  - brand guardian
  - brandbook
priority: high
intended_audience:
  - engineers
  - ai-agents
source_of_truth: true
review_cycle_days: 90
---

# Ficha de marca del proyecto

La marca que el proyecto defiende es un archivo. Brand guardian, Atelier y design context leen ese archivo y no inventan otra paleta.

## Dónde

| Qué | Path |
|-----|------|
| Ficha | `docs/03_reference/marca.md` |
| Assets | `docs/03_reference/marca/` |
| Plantilla | [`template-marca.md`](../99_meta/templates/template-marca.md) |
| Criterio | `vitals/specs/design-skills-protocol.md` § Marca del proyecto |

El framework no trae `marca.md` completo. Cada proyecto lo crea cuando brand guardian entra por primera vez. El repo del DT tampoco tiene marca propia.

`.agents/design-context.md` sigue siendo local. Su sección de marca apunta a la ficha. No copia colores en los dos lados.

## Primera vez

Brand guardian mira la ficha antes de opinar.

1. Si no está, una pregunta: ¿la marca ya existe o la estamos creando?
2. Si ya existe, pide brandbook, logo, paleta, tipografía, tono y assets. Escribe lo que llega. El resto queda `pendiente`.
3. Si no existe, abre la ficha con nombre, para quién y tono. Un color solo si la persona lo tiene. Lo demás queda `pendiente`.
4. Con la ficha presente, el juicio usa los campos completos. Un `pendiente` se nombra y no se puntúa.

La ficha crece en turnos siguientes. No se rehace la entrevista entera si el archivo ya está.

## ID

Al crear `marca.md` en un proyecto, el `id` del frontmatter es el próximo libre:

```bash
ruby scripts/sync-catalog.rb --next DESIGN
```

Después, `ruby scripts/sync-catalog.rb`.
