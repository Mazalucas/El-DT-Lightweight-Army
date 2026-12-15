---
id: DOC-OV-011
title: Decisión ECC hacia El DT
type: overview
status: canonical
owner: dt-platform
created: 2026-12-15
updated: 2026-12-15
tags: [ecc, research, framework]
domain: [overview]
summary: Qué mecanismos del repo ECC se adoptaron o descartaron en El DT.
related: [DOC-REF-023, DOC-REF-020]
priority: high
source_of_truth: true
review_cycle_days: 180
---

# Decisión ECC → DT

Research: `Research-Team/research/2026-12-15-ecc-everything-claude-code/informe.md`.

## Simplificaciones (reparación 2026-12)

- Protecciones solo **on/off**; sin perfil strict ni estadísticas.
- G3 en **pre-commit** (aviso), no hook de edición (cinco IDE).
- Red CI: `tracked-local` en doctor si un archivo local está en Git.
- Contador «destrabado» descartado (el hook no sabe si el usuario aprobó después).

## Adoptado (mecanismo, no copiar plugin)

- Guardrails opt-in (G1–G5)
- Ciclo de verificación (`/listo`)
- Regla no relajar controles
- Higiene en `dt-doctor` (H1–H6)
- Entrevista `/entrevista`
- CI + release con checksum
- Mapa de lectura de reglas (núcleo <8 KB)
- Search-first en `engineering-reuse`
- Modo `/revisar` en `qa`

## Descartado

- Plugin/hooks ECC por defecto, `continuous-learning`, `instinct-import`
- Gateguard como hook (idea en Discover + fase 6 del ciclo)
- Catálogo masivo ECC (328 skills)

Matriz resumida: `docs/03_reference/ecc-comparativa-agentes.md`.