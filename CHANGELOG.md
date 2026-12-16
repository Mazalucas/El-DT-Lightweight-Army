# Novedades

Historial de releases de **El DT**. La versión actual está en [`VERSION`](VERSION).

Cada `/guardar` que bumpéa agrega una entrada acá y publica la misma nota en [GitHub Releases](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases).

Las notas salen del tag y del commit de esa versión. No hay releases inventados para números que no se taguearon.


## [2.2.2](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v2.2.2) - 2026-12-17

Patch. El doctor deja de fallar el catálogo de documentos solo porque la fecha `updated` es de ayer.

- **Catálogo:** `ruby scripts/sync-catalog.rb --check` compara el listado de docs y deja afuera la línea `updated`. Un día nuevo ya no es drift.
- **Regenerar:** si el listado no cambió, el script no reescribe `docs/99_meta/catalog.yaml`. Si cambió, escribe el archivo y pone la fecha de hoy.
- **Sello faltante:** un catálogo sin la línea `updated` sigue siendo drift.

## [2.2.1](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v2.2.1) - 2026-12-16

Patch. En Windows PowerShell 5.1 el instalador se puede leer, y `-Check` explica cuando `python3` es el alias de la Microsoft Store.

- **Instalador Windows:** `scripts/dt-install.ps1` queda en ASCII. PowerShell 5.1 lee UTF-8 sin BOM como ANSI, y una raya dentro de un string cortaba el archivo antes de correr.
- **`-Check`:** si `py -3` responde y `python3` no, el mensaje dice que es el atajo de la Store y que hay que correr el script sin `-Check` para crear el atajo. Si el comando apunta a WindowsApps, indica dónde apagar el alias.
- **Doctor:** un `.ps1` versionado con un carácter no ASCII es error. El próximo `/actualizar-dt` no puede reintroducir el corte.

Detalle: [instalar el toolchain](docs/02_guides/instalar-toolchain-dt.md).

## [2.2.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v2.2.0) - 2026-12-15

Minor. El DT pregunta **una vez** en `/yo` para qué usás el checkout (app, asistente, proyecto o vida) y ajusta el **estante por defecto** sin bajar la calidad de documentación. Lo sensible queda fuera de Git.

- **`uso` del checkout:** `ruby scripts/dt-brief.rb` y spec `vitals/specs/checkout-uso.md`. `/entrevista` lo muestra y permite cambiarlo.
- **`/yo`:** pregunta el uso solo si falta (antes que protecciones). Guion en `welcome-message.md`.
- **Privado:** `vitals/work/inbox/{id}/private/` en `.gitignore`; guardrails y doctor frenan si se trackea.
- **Regla `02` y `/ordenar`:** mismo estante de partida según `uso`.
- **CI:** `scripts/test-dt-brief.sh`.

Detalle: [entrevista](docs/03_reference/entrevista.md) · [ordenar](docs/02_guides/ordenar-captura-conocimiento.md).

## [2.1.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v2.1.0) - 2026-12-15

Minor. Protecciones para que la IA no suba claves ni borre de más, y una forma corta de cerrar el trabajo verificado. Quien ya usa El DT sigue igual: las protecciones arrancan apagadas hasta `/guardrails`.

- **Protecciones:** `/guardrails` prende o apaga. Frenan un commit que saltea los controles (`--no-verify`, `-n`, `HUSKY=0`), archivos locales (también si los renombrás a `.env`) y claves (OpenAI, AWS, GitHub, Stripe, Slack, llaves). Preguntan antes de `rm -rf`, un push forzado o que borra una rama, `git checkout -- .`, `git restore .`, vaciar el stash, `find -delete`, un `DROP`/`TRUNCATE` y `firebase deploy` sin `--only`.
- **Verificación:** `/listo` corre el ciclo y `/revisar` lo deja escrito.
- **Contexto:** `/entrevista` guarda de qué va el proyecto en `vitals/charter/proyecto.md`.
- **Reglas:** el núcleo que siempre se lee pesa menos. El mapa dice qué regla abrir según la tarea.
- **CI:** el doctor y los tests de protecciones corren en GitHub. El release trae `SHA256SUMS`.

Detalle: [guardrails](docs/03_reference/guardrails.md) · [verificación](docs/03_reference/verificacion.md).

## [2.0.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v2.0.0) - 2026-12-10

Major. El framework ya no trae Gmail, Drive ni Calendar. Quien clona sigue armando su proyecto. Quien publicaba el DT desde el checkout oficial sigue igual.

- **Google:** salen los commands `/drive`, `/gmail` y `/calendar`, sus skills y el ADR que los instalaba. Un conector se agrega en el IDE y pasa por el freno de instalación (`DOC-DEC-006`).
- **Clone:** un nombre parecido al publisher no dispara `/oficial`. Sin la marca local, la copia es un proyecto propio.
- **Marca:** la primera vez, brand guardian pregunta si la marca ya existe. La ficha vive en `docs/03_reference/marca.md` (`DOC-DESIGN-002`). El repo del DT no trae una marca inventada.
- **Aprender:** `/aprender` mira esta conversación y propone hasta dos frases. `/aprendizajes` lista lo guardado en esta PC. El panel **Para la próxima** solo aparece si corregiste cómo debe portarse el DT en chats siguientes, una vez por conversación.
- **Dónde está:** spec `vitals/specs/modos-de-trabajo.md`, plantilla `docs/99_meta/templates/template-marca.md`, README «Qué trae».

## [1.20.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.20.0) - 2026-11-30

Minor. Quien clona el DT arma su proyecto sin elegir camino. Quien ya lo usa en el día a día sigue igual.

- **Bienvenida:** después de `/yo` pide el nombre y un sí antes de soltar la copia. No pregunta si construir, conocer o mantener el DT.
- **Postura:** el primer `/yo` sigue preguntando si el proyecto es personal o de equipo, y aclara que equipo es la estructura si vas a trabajar con agentes.
- **Dónde está:** guía `DOC-GUIDE-006` y referencia `DOC-REF-001`.

## [1.19.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.19.0) - 2026-11-25

Minor. Un script instala git, Ruby, GitHub CLI, Node y Python en macOS o Windows. Quien ya usa el DT sigue igual: Atelier y video no entran solos.

- **Instalador:** `./scripts/dt-install.sh` en macOS y `scripts/dt-install.ps1` en Windows. Si Homebrew o winget fallan, prueba Command Line Tools, zip o tarball. Lo que ya responde no se reinstala.
- **Perfil base:** git, Ruby, `gh`, Node y Python. Atelier y Remotion se piden con `--atelier`, `--video` o `--full`.
- **Bienvenida:** si falta alguna de esas herramientas, `/bienvenida` pregunta antes de instalar. Con un no, no corre el script.
- **Dónde está:** guía `DOC-GUIDE-018`, lista `scripts/dt-toolchain.list`, primer setup en el README.

## [1.18.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.18.0) - 2026-11-16

Minor. Quien abre el DT en Claude Code recibe las reglas como en Cursor. El uso en Cursor, Antigravity, Codex y Copilot no cambia.

- **Reglas:** las que dependen de archivos cargan solo al tocarlos (`paths`). Las cuatro a pedido salen de `.claude/rules/` y quedan listadas en `CLAUDE.md`.
- **Atelier:** `.claude/settings.json` corre el detector de diseño después de cada edición.
- **Dónde está:** formato `claude` en `ide-targets.yaml`, emisor `sync-ide.rb`, guía `DOC-GUIDE-001`.

## [1.17.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.17.0) - 2026-11-13

Minor. Antes de instalar algo que el proyecto no tenía, el DT para y da un veredicto. El resto de los comandos sigue igual.

- **Freno de instalación:** plugin, MCP, repo, paquete nuevo o submodule. Un veredicto: instalar, instalar con límite, o no instalar. El install sigue solo si el veredicto fue instalar y ya se había pedido.
- **Atajo:** Drive, Gmail y Calendar, cuando los pide el propio DT, se resumen en una línea. Reinstalar el lockfile no pasa por el freno.
- **Dónde está:** skill `dt-revisar-instalacion`, regla del orquestador y guía `DOC-GUIDE-017`.

## [1.16.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.16.0) - 2026-11-13

Minor. Quien ya usa el DT puede pedir `/ayuda` y recibe una bienvenida que se presenta antes de pedir el nombre. El resto de los comandos sigue igual.

- **`/ayuda`:** decís qué necesitás y el DT señala un comando o un especialista, con una alternativa. Si no decís nada, ofrece tres caminos y cierra en `/orquestar`.
- **Bienvenida:** el primer mensaje dice para qué existe el DT, el objetivo y cómo empezar (`/yo` con nombre, rol y objetivo). `/ayuda` queda como salida si no sabés qué pedir. El camino de un clone se pregunta después de identificarte.
- **Identidad en cada commit:** `/yo` instala un hook que agrega `DT-Member` en los commits de un proyecto propio. En el checkout oficial no estampa: el framework se publica sin operador.

## [1.15.1](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.15.1) - 2026-11-11

Patch. La bienvenida explica más sin dejar de ser de a un paso; `/bootstrap` ya no vuelve a preguntar la postura.

- **Bienvenida con microexplicaciones:** el primer mensaje dice quién es el DT, para qué está y en qué ayuda. Cada paso trae **Qué hacemos** y **Por qué sirve**, con un único 👉 y hasta 12 líneas. El cierre de cada camino muestra **Qué más podés hacer** y el ritual diario.
- **Caminos completos:** «Conocer» invita a probar con un pedido chico; «Mantener» guía a `/oficial`.
- **`/bootstrap` conversacional:** una pregunta por mensaje (nombre, dónde se guarda, historial), resumen de máximo 6 puntos antes del OK y detección automática de la raíz.
- **Postura conservada:** `/bootstrap` mantiene `collaboration.yaml` si existe (el template nunca la publica), así el `/yo` final no repregunta.
- **`/bootstrap` más robusto:** stash antes de soltar el remoto y pop antes del historial limpio, respaldo de `.git` y submódulos registrados de nuevo.

## [1.15.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.15.0) - 2026-11-10

Minor. La primera vez es una charla guiada; el framework queda más limpio y con un criterio único para el contexto de diseño.

- **Bienvenida conversacional:** `/bienvenida` guía de a un paso por mensaje, con opciones numeradas y caminos claros (construir tu proyecto, conocer el DT, mantener el DT).
- **Roster tras `/bootstrap`:** el primer `/yo` en el proyecto nuevo te registra en el roster aunque confirmes la identidad previa.
- **Limpieza del template:** fuera rastros no genéricos y comandos huérfanos; `vitals/security/baseline.yaml` y `vitals/pulse/current.md` quedan como plantillas vacías.
- **"Memoria del equipo":** la metáfora del contexto compartido se renombra; docs `memoria-equipo-mecanismos-dt.md` y `google-contexto-setup.md`.
- **Pulse local en el checkout oficial:** las entries no se versionan; solo `current.md`, `.gitkeep` y `_plantilla.md`. `/bootstrap` conserva la plantilla al limpiar.
- **dt-doctor:** chequeo de pulse privado en el checkout oficial y aviso de comandos huérfanos fuera de `commands-meta.yaml`.
- **Gate de publicación:** sacar del repo un archivo privado ya no bloquea `/guardar`; uno nuevo o modificado sigue bloqueando (cubierto en `self-check`).
- **Contexto de diseño, criterio único:** `SPEC-DESIGN-001` define ruta (`.agents/design-context.md`, local), quién lo escribe y formato (`context-schema.md`: frontmatter con `register`, dials V/M/D = densidad visual / movimiento / profundidad, sección `Anti-patterns`). Sin rutas legacy.
- **Ruta canónica de product-marketing:** las skills de marketing leen solo `.agents/product-marketing.md` (local); si aparece una copia vieja, ofrecen moverla.

## [1.14.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.14.0) - 2026-10-26

Minor. Quien ya usa agentes en el roster gana herramientas de coordinación; sin agentes, el cambio es casi invisible (regla `31-agent-inbox` solo al tocar inbox).

- **Checkout compartido.** `dt-agent sync` publica solo tus mensajes sin bump; `dt-doctor` tolera mismo `owner`+`runtime` y no avisa en `archive/`.
- **Ciclo de mensajes.** `cancel` pasa a `cancelled`; `fyi` con vencimiento, `ack --fyi`, broadcast `send --to a,b,c`; owner `--on-behalf` en park/resume/cancel/escalate.
- **Carril y pausa** (completan lo de 1.13): `escalate`, `park`/`resume`, carril `priority/`.
- **Endurecimiento.** Ids validados, rutas confinadas al inbox, `activate` solo con `/yo` humano, registro atómico, topes en `dt-doctor`.
- **Contexto.** Regla `31-agent-inbox` (condicional); `AGENTS.md` más corto; `vitals/relay/` en `/actualizar-dt`. Feature marcada **experimental** en el spec.

## [1.13.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.13.0) - 2026-10-24

Minor. Quien ya usa el DT sigue igual: sin agentes en el roster, nada cambia.

- **Agentes miembro.** Un agente persistente se da de alta en `roster.yaml` (`kind: agent`) con un `owner` humano. Entra `pending`; solo su owner lo activa, pausa o retira.
- **Inbox entre miembros.** `vitals/work/inbox/{id}/`, un archivo por mensaje. Estados `open`, `claimed`, `done`, `declined`; cancelación por el remitente, vencimiento y topes (duplicados, pendientes, hilos).
- **`dt-agent.sh`.** Un comando para alta, login, envío y estados. Hace cumplir el contrato; los agentes no editan roster ni estados a mano.
- **`dt-doctor`.** Valida roster e inbox, avisa mensajes olvidados o vencidos y cruza el estado de un agente con el autor del commit y el email del owner.
- **`AGENTS.md`.** Sección para agentes autónomos: cómo darse de alta y qué hacer en cada corrida. ADR-007.

## [1.12.1](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.12.1) - 2026-10-24

Patch. Quien ya usa el DT sigue igual; el orden y el guardado quedan más explícitos.

- **Loop `07`.** Cortes escritos: 3 pasadas de `dt-doctor`, no-progreso y freno `stop`/`pará`.
- **Bugfix.** Regla `30-testing`: reproducir, causa raíz y test que falle antes del arreglo.
- **`/guardar`.** En el repo canónico actualiza `vitals/pulse/`; `dt-doctor` falla si el pulse no refleja `VERSION`.
- **Historial.** La tabla de evolución en DOC-OV-004 remite a `CHANGELOG.md` para releases recientes.

## [1.12.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.12.0) - 2026-10-05

Minor. Quien ya usa el DT sigue con `/drive`, `/gmail` y `/calendar`.

- **`/skills`.** Una skill se escribe en `.cursor/skills/` y se copia a todos los IDE. `audit-skills.rb` entra en `dt-doctor`.
- **Google sin Cloud Console.** Si Antigravity o Claude no muestran Authenticate, el DT para. Marketplace / Store / Connectors primero. No recorre el runbook de IT en ese chat.

## [1.11.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.11.0) - 2026-10-05

Minor. Quien ya usa el DT sigue con `/drive`, `/gmail` y `/calendar`.

- **MCP oficiales de Google.** Esos commands instalan el plugin o conector del IDE (marketplace en Cursor; MCP remoto de Google en Antigravity/Claude). `google-drive-dt` queda descontinuado.
- **Postura igual.** Drive solo lectura; Gmail no envía (sí borrador en hilo y etiquetas); Calendar borra solo con confirmación.
- **`setup-drive.sh`.** Ya no pide JSON Desktop. Imprime la guía del IDE o saca el servidor viejo con `--remove-legacy`.
- **ADR-006** (`DOC-DEC-006`). Guía y runbook de admin actualizados.

## [1.10.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.10.0) - 2026-10-02

Minor. Quien ya usa el DT sigue con los mismos comandos.

- **`/auditoria-legal`.** Especialista #24: territorio antes de puntuar, catálogo fechado y lo que el código no cubre. Informe gitignoreado en `vitals/work/audits/`.
- **Locale UTF-8.** `/guardar` y `dt-doctor` ya no revienten si la máquina está en `LANG=C` (Claude Code, CI). Los scripts fuerzan UTF-8.
- **Gate de publicación.** Si el agente no puede leer el llavero de `gh`, el mensaje dice sandbox/keyring. No te trata como si no fueras el publisher.

## [1.9.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.9.0) - 2026-09-28

Minor. Quien ya usa el DT sigue con los mismos comandos.

- **Gmail y Calendar.** `/gmail` y `/calendar` comparten el login de `/drive`. El DT pregunta si autorizás una app o las tres. Gmail prepara borradores y no envía mail. Calendar lista y crea eventos.
- **Versión del producto.** En un repo que adopta el DT, `/guardar` conserva el semver de la app. No copia el número del framework.
- **Esta página.** El historial queda acá, enlazado desde el README. El mismo texto sale en GitHub Releases.

## [1.8.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.8.0) - 2026-09-23

Minor. Publicación oficial, contexto local y carriles de video.

- **`/oficial`.** Esta carpeta puede pushear al remoto oficial. `/guardar` corre el gate antes del bump. Sesión, inbox y perfil de `/dt-config` quedan en la máquina. En ese remoto, `roster.yaml` viaja con `team: []`.
- **`/dt-config`.** Elige qué reglas extra entran en cada mensaje. El perfil no pide `/yo`.
- **Video.** [`tools/video/ROUTING.md`](tools/video/ROUTING.md): `/recordly`, `/brag`, Hyperframes o `/remotion`.
- **`/analisis-propuesta`.** Panel de modelos distintos al autor, en dos rondas, solo diagnóstico.
- **Postura.** `/yo` deja el trabajo en `personal` o `team`. En el checkout oficial vive en `vitals/ops/collaboration.local.yaml`.
- **Atelier.** El router carga el context adapter de Impeccable y su playbook.

## [1.7.11](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.7.11) - 2026-08-04

`/ordenar` y `/hack`: skills, subagente hack-audit, docs y README.

## [1.7.10](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.7.10) - 2026-07-30

`/drive` documentado en el README: para qué sirve y el flujo `/yo` → `/drive` → consulta.

## [1.7.9](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.7.9) - 2026-07-30

Cada `/guardar` con cambios bumpéa, sincroniza y tagea.

## [1.7.8](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.7.8) - 2026-07-21

Sync de semver unificado y corrección de `dt-tag-version.sh` en el release.

## [1.7.7](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.7.7) - 2026-07-21

Tag obligatorio en `/guardar` cuando cambia `VERSION`.

## [1.7.6](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.7.6) - 2026-07-21

Menos contexto fijo: reglas condicionales, Esencia DT y `GUIDE.md`.

## [1.7.3](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.7.3) - 2026-06-30

Template DT v1.7.3.

## [1.6.3](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.6.3) - 2026-05-29

Catálogo de 20 subagentes.

## [1.6.2](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.6.2) - 2026-05-29

Pack de skills de marketing.

## [1.6.1](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.6.1) - 2026-05-28

Template v1.6.1.

## [1.6.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.6.0) - 2026-05-27

Memoria del equipo colaborativa, sesión local y rutina Git.

- Ritual `/actualizar` → `/yo` → `/guardar`.
- La sesión local la crea solo `/yo`.
- `DOC-OV-004`, `DOC-REF-001`, `DOC-OPS-001`.

## [1.4.1](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.4.1) - 2026-04-20

Banner del README y asset en el repo.

## [1.4.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.4.0) - 2026-04-19

README en inglés, quick setup y comandos de IDE explícitos.

## [1.3.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.3.0) - 2026-04-19

README de adopción, protocolos DT, Vitals y créditos.

## [1.2.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.2.0) - 2026-04-19

Vitals, pipeline macro/micro, `/fast-lane` y docs de adopción.

## [1.1.0](https://github.com/Mazalucas/El-DT-Lightweight-Army/releases/tag/v1.1.0) - 2026-02-05

Soporte multi-IDE: Cursor y Antigravity.

---

Tags que no son el semver del DT: `pitch-media`.
