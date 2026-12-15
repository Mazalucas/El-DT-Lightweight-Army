---
id: DOC-REF-023
title: ECC vs DT — comparativa de agentes
type: reference
status: canonical
owner: dt-platform
created: 2026-12-15
updated: 2026-12-15
tags: [ecc, agents, research]
domain: [reference]
summary: Matriz de los 24 especialistas DT frente a agentes ECC (commit a708b41).
related: [DOC-OV-011]
priority: medium
source_of_truth: true
review_cycle_days: 180
---

# ECC vs DT — 24 especialistas

Commit ECC auditado: `a708b41`. Fuente: informe Research Team 2026-12-15.

| Especialista DT | ECC cercano | Veredicto | Motivo (una línea) |
|-----------------|-------------|-----------|-------------------|
| arquitecto | architect | mejorar | Plantilla de plan por archivo más explícita |
| auditoria-legal | — | dejar | Sin par ECC; dominio propio |
| brand-guardian | brand-discovery | tomar | Reforzar con `/entrevista` y marca |
| content-creator | — | dejar | DT ya cubre multi-canal |
| data-auditor | — | dejar | Regla 16 + skill propia |
| development-planner | planner | mejorar | Comparar checklist de fases |
| devops | — | dejar | Regla 40 + skill deploy |
| doc | documenter | mejorar | Niveles DT ya superan ECC |
| feedback-synthesizer | — | dejar | Rol táctico acotado |
| frontend | — | dejar | Regla 20 + skill |
| growth-hacker | — | dejar | Skill separado |
| hack-audit | security-reviewer | mejorar | Modo ligero en `/revisar` |
| marketing-strategist | product-lens (parcial) | mejorar | 42 skills tácticas ya |
| operations-maintainer | — | dejar | Runbooks en docs/06 |
| pitch-specialist | — | dejar | Sin equivalente ECC |
| prd-creator | — | dejar | PRD propio |
| product-strategist | product-lens | mejorar | Diagnóstico antes de build |
| qa | code-reviewer, pr-test-analyzer | tomar | `/revisar` + verification-loop |
| remotion-producer | — | dejar | Carril video propio |
| researcher | — | dejar | Skill research estándar |
| srd-creator | — | dejar | PRD→SRD propio |
| storytelling-specialist | — | dejar | Sin par ECC |
| ui-designer | brand-discovery (parcial) | tomar | Atelier + entrevista |
| ux-researcher | — | dejar | Personas/journey propios |

Skills meta DT (no fila): `dt-entrevista` ↔ codebase-onboarding (**tomar**, hecho). `engineering-reuse` ↔ search-first (**tomar**, hecho). 40+ reviewers por lenguaje ECC: **dejar**. Hooks ECC por defecto: **no instalar**.