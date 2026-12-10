# Brand manual — checklist mínimo (presentaciones)

Usar antes de una presentación (slide deck HTML, scroll pitch, Keynote spec).

## Gate

La fuente es `docs/03_reference/marca.md` (`DOC-DESIGN-002`). Leela primero.

- Si no existe, no generes la presentación y no entrevistes acá. Seguí el gate de brand guardian: una pregunta, ¿la marca ya existe o la estamos creando?
- Si existe, usá los campos completos. Un `pendiente` se nombra. No inventes el valor para poder seguir.

## Checklist (entrevista rápida)

### Identidad

- [ ] Nombre de marca / producto
- [ ] Logo (archivo o descripción del wordmark)
- [ ] Tagline opcional

### Color

- [ ] Color primario (hex)
- [ ] Color acento / énfasis (hex)
- [ ] Fondo preferido (oscuro / claro / mixto)
- [ ] Neutros para texto secundario
- [ ] Colores **prohibidos** (si aplica)

### Tipografía

- [ ] Fuente display (títulos)
- [ ] Fuente body (párrafos)
- [ ] URL Google Fonts o archivos self-hosted

### Tono y restricciones

- [ ] Tono: formal / expresivo / técnico / cercano
- [ ] Uso de fotos vs ilustración vs iconografía
- [ ] Restricciones legales (confidencialidad, disclaimers)

### Assets opcionales

- [ ] Imágenes de producto / mockups
- [ ] Videos (URLs o archivos)
- [ ] Logos de partners

## Dónde registrar

La ficha `docs/03_reference/marca.md` guarda logo, color, tipo, tono y restricciones. Assets en `docs/03_reference/marca/`.

En `.agents/design-context.md` la sección Brand manual solo apunta:

```markdown
## Brand manual

- **Ficha:** docs/03_reference/marca.md
- **Estado:** draft | active
```

Mapear a tokens:

- Slide deck HTML → `frameworks/slide-deck-html/tokens.css` (`--deck-*`)
- Scroll pitch → tokens del design system elegido

## Si el operador no puede completar

Ofrecer:

1. **Opción A:** brand guardian escribe `docs/03_reference/marca.md` con lo que haya y el resto en `pendiente`
2. **Opción B:** design system Atelier default (Material, Carbon, etc.) con placeholders neutros — la ficha dice que falta marca real
3. **Opción C:** posponer la presentación hasta recibir el brandbook

No inventar paleta de un cliente conocido ni copiar estilos de propuestas confidenciales compartidas como referencia estructural.
