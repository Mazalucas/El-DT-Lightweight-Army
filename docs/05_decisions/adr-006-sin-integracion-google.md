---
id: DOC-DEC-006
title: "ADR-006: El DT no incluye Gmail, Drive ni Calendar"
type: decision
status: canonical
owner: dt-platform
created: 2026-10-02
updated: 2026-12-10
tags:
  - adr
  - google
  - mcp
domain:
  - meta
summary: El DT no mantiene un MCP propio ni flujos para instalar Gmail, Drive o Calendar. Esos commands, skills y selectores salen del framework.
related:
  - DOC-DEC-001
  - DOC-GUIDE-017
keywords:
  - mcp
  - gmail
  - drive
  - calendar
priority: high
intended_audience:
  - engineers
  - ai-agents
source_of_truth: true
review_cycle_days: 180
---

# ADR-006: El DT no incluye Gmail, Drive ni Calendar

## Summary

El framework no distribuye ni instala conectores de Gmail, Drive o Calendar. Quien los quiera los agrega en el IDE como cualquier otro MCP externo, y pasa por el freno de instalación.

## Contexto

El DT llegó a tener un servidor propio, `google-drive-dt` (`@ibarcarty/mcp-server-google-drive`), y después lo reemplazó por flujos que instalaban los MCP oficiales del IDE (`/drive`, `/gmail`, `/calendar`). Esos flujos seguían siendo producto del framework: skills, reglas, selectores locales y un script de setup.

Esa superficie no se usa. Mantenerla obliga a documentar marketplaces, OAuth y una postura de lectura que el conector oficial no garantiza.

## Decisión

1. Salen del DT los commands `/drive`, `/gmail` y `/calendar`, las skills `dt-drive`, `dt-gmail` y `dt-calendar`, las reglas `18`, `19` y `21`, la spec `google-apps-mcp.md` y `scripts/setup-drive.sh`.
2. Salen los selectores `drive-context.yaml`, `gmail-context.yaml`, `calendar-context.yaml` y `google-apps.yaml`.
3. No se reinstala `google-drive-dt` ni se documenta el alta en Google Cloud desde el chat.
4. Un conector de Google que alguien pida después se trata como instalación externa (`DOC-GUIDE-017`).

## Alternativas consideradas

- **Dejar los flujos que instalan el MCP oficial.** Descartada: el DT seguiría siendo el instalador y el manual de esas tres apps.
- **Volver al servidor propio.** Descartada: duplica lo que publican Google y los IDE, y ya se había dejado de mantener.

## Consecuencias

- Quien ya tenga el plugin en el IDE lo sigue usando por su cuenta. El DT no lo configura ni limita sus tools.
- `DOC-GUIDE-009` y `DOC-OPS-002` quedan retirados. Este ADR conserva el número `DOC-DEC-006`.
- Los pulsos y el changelog anteriores describen la integración que existió. No son el contrato vigente.

## Related docs

- [Revisar antes de instalar](../02_guides/revisar-instalacion.md) (`DOC-GUIDE-017`)
