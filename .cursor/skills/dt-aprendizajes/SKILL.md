---
name: dt-aprendizajes
description: "[Rutina] Ver o soltar lo que este proyecto recuerda entre chats. Use when the user invokes /aprendizajes."
---

# dt-aprendizajes

**`/aprendizajes` es la lista de este proyecto.** No mira la conversación: eso es **`/aprender`**.

Archivo local (no Git): `vitals/ops/modos.yaml`. Script: `scripts/dt-modos.rb`.

1. `ruby scripts/dt-modos.rb panel --review` (o `text --review` si no hay visualización).
2. Si suelta una frase: `ruby scripts/dt-modos.rb apply --phrase "Olvidar modo-YYYYMMDD-NNN"`.
3. No propongas frases nuevas en este comando.
