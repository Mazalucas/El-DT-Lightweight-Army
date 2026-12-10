# Modos de trabajo — proponer en el chat, guardar solo lo aceptado

## Objetivo

El DT **aplica** lo ya aceptado y **casi nunca pregunta**. El panel no es un cierre habitual.

Una frase se propone solo cuando la persona corrigió cómo debe portarse el DT en **chats siguientes**. Una sola corrección de ese tipo alcanza. No hay umbral de tres veces. El silencio es el default: la mayoría de los turnos no muestran panel.

Lo aceptado queda en esta máquina y entra en chats siguientes. No se convierte solo en una regla del repo.

## Archivo local (no Git)

`vitals/ops/modos.yaml` — gitignored. Script: `scripts/dt-modos.rb`.

| Campo | Valores |
|-------|---------|
| `id` | `modo-YYYYMMDD-NNN` |
| `text` | Frase corta, una línea |
| `status` | `aceptada` \| `retirada` |
| `firmeza` | `una_vez` \| `repetida` |

- **aceptada:** el DT la lee al empezar y la aplica sin volver a preguntar.
- **retirada:** no se vuelve a proponer esa frase (ni variantes obvias).
- **repetida:** si el usuario acepta de nuevo algo equivalente, se marca `repetida` (más peso, sin repreguntar).

## Cuándo proponer

**Default: no preguntar.** Como máximo **un** panel por conversación.

Las tres condiciones, juntas:

1. La persona corrigió un comportamiento del DT que debe valer **en el próximo chat** (cómo preguntar, qué no repetir, cómo arrancar). No cuenta el contenido de la tarea de hoy.
2. La frase no está aceptada ni retirada, y no repite lo que acaba de decir en este mismo mensaje.
3. El turno no está esperando otra decisión (gate, alternativa abierta, `/fast-lane`, o una implementación que ya pidió).

Si las tres se cumplen, el panel **reemplaza** el siguiente paso. No se suma otra pregunta.

### Anticipar el no

No preguntes en estos casos, aunque “suene” a modo de trabajo:

| Situación | Por qué no |
|-----------|------------|
| Cierre de una tarea pedida (código, docs, plan) | El resultado ya es el pedido. No es una preferencia de chats futuros. |
| Detalle de esta conversación (un nombre, un archivo, un sí a implementar) | Muere con el hilo. |
| Ya hay una pregunta o una decisión abierta | El panel competiría con el siguiente paso real. |
| `/fast-lane`, postura de ejecutar, o la persona dijo que avances | Preguntar frena lo que pidió. |
| Gate, `/yo`, `/bienvenida`, respuesta de una línea | No es un cierre de modo. |
| Esta conversación ya mostró **Para la próxima** | Una vez por chat. |
| La frase ya está en `aceptada` o `retirada`, o es casi la misma | Se aplica o se calla. No se reofrece. |
| Estás por proponer “guardar este mecanismo” o “preguntar menos” | Si el tema del turno es el propio panel, no lo abras. |

## Panel (propuesta)

Mismo patrón que `/dt-config`: HTML inline en Cursor; fallback de texto.

```bash
ruby scripts/dt-modos.rb panel --text "La frase propuesta"
```

Título **Para la próxima.** Tres respuestas (la frase en negrita es lo que el usuario manda):

| Respuesta | Efecto |
|-----------|--------|
| `Quedarme con esto` | `aceptada` con el `--text` del panel |
| `Ahora no` | no escribe |
| `No volver a proponer` | `retirada` con ese `--text` |

```bash
ruby scripts/dt-modos.rb apply --phrase "Quedarme con esto" --text "…"
ruby scripts/dt-modos.rb apply --phrase "Ahora no"
ruby scripts/dt-modos.rb apply --phrase "No volver a proponer" --text "…"
```

## A pedido

- **`/aprender`** mira la conversación actual y propone como máximo dos frases, con el mismo panel. Nada se guarda solo.
- **`/aprendizajes`** es lo que este proyecto ya recuerda (en esta PC, fuera de Git). Ahí se ve y se suelta.

El panel **Para la próxima** nombra los dos comandos. Esa nota no se repite en otros mensajes.

## Revisión (`/aprendizajes`)

```bash
ruby scripts/dt-modos.rb panel --review
ruby scripts/dt-modos.rb apply --phrase "Olvidar modo-YYYYMMDD-NNN"
```

Lista aceptadas y retiradas; permite soltar una aceptada.

## Al empezar

El DT (y `/yo`) leen las aceptadas:

```bash
ruby scripts/dt-modos.rb summary
```

Una línea si hay frases aceptadas; silencio si no hay archivo o está vacío. La lista completa solo con `/aprendizajes`.

## Contexto

- Las frases aceptadas son **solo texto local**; el costo fijo es lo que pesa el archivo (típicamente pocas líneas).
- La regla `01-protocolos-dt` describe cuándo proponer y leer.
- **Memoria sugerida** (`vitals/specs/protocolo-memoria-dt.md`) es otro carril: promover un modo ya aceptado a parche de regla del repo **solo si el usuario lo pide**. No es la puerta de este flujo.

## Prohibiciones

- No escribir secretos en `modos.yaml`.
- No auto-aceptar sin la frase del usuario.
- No commitear `vitals/ops/modos.yaml`.