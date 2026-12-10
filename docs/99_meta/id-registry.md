---
id: DOC-META-002
title: Registro de prefijos DOC-<DOMINIO>
type: reference
status: canonical
owner: dt-platform
created: 2026-04-19
updated: 2026-12-10
tags:
  - documentation
  - ids
domain:
  - meta
summary: Prefijos permitidos para IDs DOC-<DOMINIO>-<NNN>. Registrar una fila antes de emitir el primer ID en un prefijo nuevo.
related:
  - DOC-META-001
keywords:
  - id
  - registry
  - domain
priority: high
intended_audience:
  - engineers
  - ai-agents
source_of_truth: true
review_cycle_days: 90
---

# Registro de prefijos `DOC-<DOMINIO>`

Antes de crear un documento con un prefijo nuevo, añadí una fila a esta tabla (PR o commit con contexto).

| Prefijo (`DOMINIO`) | Descripción | Ejemplos |
|---------------------|-------------|----------|
| META | Meta-documentación, protocolo, políticas editoriales | DOC-META-001 … DOC-META-002 |
| GUIDE | Guías how-to del repositorio / DT | DOC-GUIDE-001 … DOC-GUIDE-008; DOC-GUIDE-009 retirado (2026-12-10, integración Google); reservados para proyectos consumidores: DOC-GUIDE-010 … DOC-GUIDE-015; DT: DOC-GUIDE-016 (`/ordenar`), DOC-GUIDE-017 (revisar instalación), DOC-GUIDE-018 (toolchain macOS/Windows) |
| OV | Overview, índices de capa, quickstart, portal `docs/README` | DOC-OV-001 … DOC-OV-010 (DOC-OV-004 = memoria del equipo; DOC-OV-010 = índice de guías) |
| OPS | Operaciones, runbooks en `06_operations` | DOC-OPS-001; DOC-OPS-002 retirado (2026-12-10, runbook Google Workspace) |
| CONCEPT | Conceptos en `01_concepts` | DOC-CONCEPT-001 |
| REF | Referencia técnica en `03_reference` | DOC-REF-001 … DOC-REF-012 |
| ARCH | Arquitectura en `04_architecture` | DOC-ARCH-002 |
| DEC | Decisiones / ADRs en `05_decisions` | DOC-DEC-001 … DOC-DEC-006 |
| DESIGN | Conceptos, guías y referencia Atelier | DOC-DESIGN-001 … DOC-DESIGN-002 (ficha de marca) |
| GLOSS | Glosario en `07_glossary` | DOC-GLOSS-001 |
| FAQ | Preguntas frecuentes (plantilla `template-faq.md`) | DOC-FAQ-001 … (aún sin docs publicados) |

**Convención:** `DOC-<DOMINIO>-<NNN>` con `NNN` numérico de al menos tres dígitos (001, 002, …). Mismo dominio puede tener muchos números.

**Próximo ID libre:** `ruby scripts/sync-catalog.rb --next <DOMINIO>` (ej. `--next OV`). El catálogo `catalog.yaml` se **deriva** del frontmatter: `ruby scripts/sync-catalog.rb`.

## Related docs

- [Protocolo de documentación orientada a IA](protocolo-documentacion-ia.md) (`DOC-META-001`)
