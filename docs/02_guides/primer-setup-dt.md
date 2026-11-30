---
id: DOC-GUIDE-006
title: "Primer setup El DT — post-clone sin saber Git"
type: guide
status: canonical
owner: dt-platform
created: 2026-06-23
updated: 2026-11-30
tags:
  - onboarding
  - setup
  - bienvenida
  - first-run
domain:
  - meta
summary: Primera vez tras clonar El DT — /bienvenida te identifica y convierte la copia en tu proyecto, sin preguntar el camino.
related:
  - DOC-GUIDE-001
  - DOC-GUIDE-007
  - DOC-GUIDE-018
  - DOC-OV-004
  - DOC-OPS-001
keywords:
  - clone
  - bienvenida
  - yo
  - onboarding
priority: high
intended_audience:
  - engineers
  - ai-agents
  - non-developers
source_of_truth: true
review_cycle_days: 90
---

# Primer setup El DT — post-clone

## Summary

Tras clonar el repo, escribí **`/bienvenida`**: el DT te guía de a un paso. No necesitás Ruby, npm ni elegir IDE — el DT ya trae la estructura multi-IDE en Git.

## Pasos (tarjeta)

```text
1. git clone <url-del-repo>
2. cd <carpeta-del-repo>
3. Abrí Cursor, Antigravity, Claude Code u otro IDE soportado
4. En el chat: /bienvenida
5. /yo → "Soy Ana García, analista"
6. Nombre del proyecto y un sí
7. Trabajá y al cerrar: /guardar
```

**`/actualizar`** sincroniza tu proyecto y avisa si hay release nuevo del framework DT (→ `/actualizar-dt`). No en un clone recién hecho salvo que el remoto ya tenga novedades.

## Qué hace `/bienvenida`

Es una charla corta. La IA revisa la estructura en silencio y se presenta (quién es, para qué está y en qué te ayuda). Después, `/yo`. En un clone del DT el paso siguiente ya es tu proyecto: te pide el nombre y un sí antes de soltar la copia. No pregunta si querés construir, conocer o mantener el DT. Quien publica el framework lo hace con `/oficial` en su carpeta, sin que esta charla lo ofrezca. Cada paso te dice **qué hacemos** y **por qué sirve**. Al final te muestra **qué más podés hacer** y el ritual diario. Si falta estructura, te pide **`/setup`**. Si faltan git, Ruby, GitHub CLI, Node o Python, pregunta si instalarlos y solo corre el script si decís que sí. No borra carpetas hasta ese sí. Registra el upstream del DT como consumidor y el hook `pre-push`, local y sin commit.

Si abrís el repo por primera vez **sin** haber corrido `/yo`, la IA puede arrancar la misma charla por su cuenta.

Si algo falta → te lo dice en español claro; **`/setup`** repara drift; re-clonar solo si el clone está roto.

## Toolchain (Ruby, Node, Python, GitHub CLI)

El script deja git, Ruby, GitHub CLI, Node.js y Python, y si un camino falla prueba el siguiente: [instalar-toolchain-dt.md](instalar-toolchain-dt.md) (`DOC-GUIDE-018`). Podés correrlo vos antes de la charla. Si no, `/bienvenida` pregunta y solo instala con un sí. Atelier y Remotion no entran en el perfil base.

## Qué hace `/yo`

Crea tu identidad **solo en esta PC** (`vitals/ops/session.yaml`). No va a GitHub.

## Qué NO se toca

| Path | Motivo |
|------|--------|
| `vitals/ops/session.yaml` | Solo local |
| `.env`, credenciales | Secretos |
| `vitals/workspace.yaml` | Multi-repo local |

## Si algo no carga después de un pull grande

Usá **`/setup`** (repair) — requiere Ruby en la máquina; ver [ide-setup.md](ide-setup.md) (`DOC-GUIDE-001`).

## Ritual diario (después del primer día)

```text
/actualizar  →  /yo  →  trabajar  →  /guardar
```

## Related docs

- [Actualizar framework DT](actualizar-framework-dt.md) (`DOC-GUIDE-007`)
- [Configuración multi-IDE](ide-setup.md) (`DOC-GUIDE-001`)
- [Memoria del equipo](../00_overview/memoria-equipo-mecanismos-dt.md) (`DOC-OV-004`)
- [Colaboración Git](../06_operations/git-colaboracion-dt.md) (`DOC-OPS-001`)
- [Instalar el toolchain](instalar-toolchain-dt.md) (`DOC-GUIDE-018`)
