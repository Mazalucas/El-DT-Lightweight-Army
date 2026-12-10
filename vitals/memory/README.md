# Memoria sugerida del DT (`vitals/memory`)

La memoria aquí **no sustituye** las Project Rules del IDE. Es un **bandeja de propuestas** para promover un patrón a regla versionada.

El aprendizaje día a día de **cómo trabajar** va por [**modos de trabajo**](../specs/modos-de-trabajo.md) (`vitals/ops/modos.yaml`, local). Esta carpeta es el carril aparte.

## Flujo

1. **inbox/** — Propuestas con `status: proposed`. Incluir siempre `evidence[]` (p. ej. `pulse_id`, commits, enlaces).
2. El **usuario aprueba o rechaza** explícitamente en conversación.
3. **accepted/** — Copia archivada de lo aprobado (historial). La aplicación real es un **patch manual** a `.cursor/rules/`, User Rules, o proyecto.

**Nunca** promover a reglas ejecutables sin confirmación del usuario.

Especificación completa: [../specs/protocolo-memoria-dt.md](../specs/protocolo-memoria-dt.md).
