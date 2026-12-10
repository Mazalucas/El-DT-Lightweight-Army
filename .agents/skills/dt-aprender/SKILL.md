---
name: dt-aprender
description: "[Rutina] Mirar esta conversación y proponer qué recordar. Use when the user invokes /aprender."
---

# dt-aprender

**`/aprender` mira esta conversación.** No abre la lista guardada: eso es **`/aprendizajes`**.

Spec: [`vitals/specs/modos-de-trabajo.md`](../../../vitals/specs/modos-de-trabajo.md). Script: `scripts/dt-modos.rb`.

1. Leé **este** chat, no otros.
2. Elegí como máximo **dos** frases que cumplan las tres condiciones de la regla `01` (valen en chats siguientes, no están aceptadas ni retiradas, no son el encargo de hoy). Para saber si ya están, `ruby scripts/dt-modos.rb text --review`.
3. Si no hay ninguna, decilo en una línea y no abras el panel.
4. Mostrá el panel de la primera. Esperá.

```bash
ruby scripts/dt-modos.rb panel --text "LA FRASE"
ruby scripts/dt-modos.rb apply --phrase "…" --text "LA FRASE"
```

5. Si aceptó o dijo ahora no, y hay una segunda frase distinta, mostrá ese panel. Si dijo **No volver a proponer**, no sigas con una variante.
6. Nada se guarda sin `apply`. Lo aceptado queda en este proyecto, en esta PC (`vitals/ops/modos.yaml`, no va a Git).

## Cierre **Para la próxima**

El silencio es el default. El panel solo si la regla `01` lo pide y esta conversación todavía no lo mostró. El HTML ya nombra `/aprender` y `/aprendizajes`. No los repitas al lado.

## No hacer

- No uses `/aprender` para listar lo guardado.
- No auto-aceptes.
- No ofrezcas estos comandos en cierres que no sean el panel.
