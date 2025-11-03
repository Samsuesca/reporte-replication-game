# 📍 Guía de Uso de Mapas - Replicación Kumar & Liang (2024)

## Resumen Ejecutivo

Se generaron **13 mapas estáticos** y **3 mapas animados** visualizando la evolución espacial de variables clave del paper Kumar & Liang (2024).

---

## 🎯 ¿Qué Muestran los Mapas?

### Hallazgo Principal:
**Texas experimenta una reducción relativa en Labor Force Participation Rate (LFPR) después de legalizar Home Equity Loans en 1997 y HELOC en 2003, mientras otros estados mantienen o aumentan su participación laboral.**

---

## 📊 Catálogo de Mapas

### CATEGORÍA 1: Variable Dependiente (LFPR)

#### Mapas Individuales:
| Archivo | Descripción | Uso |
|---------|-------------|-----|
| `lfpr_pre_treatment.png` | LFPR promedio 1992-1997 | Baseline antes del tratamiento |
| `lfpr_post_hel.png` | LFPR promedio 1998-2003 | Efecto de HEL |
| `lfpr_post_heloc.png` | LFPR promedio 2004-2007 | Efecto de HELOC |
| `lfpr_change_pre_post.png` | Cambio pre vs post | Visualizar efecto del tratamiento |
| `lfpr_evolution.gif` | Evolución año a año | Mostrar dinámica temporal |

#### Panel Comparativo:
| Archivo | Descripción |
|---------|-------------|
| `panel_lfpr_3periodos.png` | **FIGURA CLAVE**: Compara los 3 períodos lado a lado |

**Uso recomendado**: Usar el panel en presentaciones principales, mapas individuales para profundizar.

---

### CATEGORÍA 2: Mecanismo (House Prices)

| Archivo | Descripción |
|---------|-------------|
| `hpi_pre_treatment.png` | HPI antes de reforma |
| `hpi_post_heloc.png` | HPI después de HELOC |
| `hpi_evolution.gif` | Evolución precios 1992-2007 |

**Insight**: Los precios de vivienda aumentan en todo el país (incluyendo Texas), generando home equity que puede ser extraído gracias a HEL/HELOC.

---

### CATEGORÍA 3: Paneles Comparativos (Figuras para Paper)

| Archivo | Contenido | Uso Principal |
|---------|-----------|---------------|
| `panel_lfpr_3periodos.png` | LFPR en 3 períodos | **Figura 1 del reporte** |
| `panel_lfpr_hpi_pre.png` | LFPR y HPI baseline | Establecer comparabilidad pre-tratamiento |
| `panel_cambios_lfpr_hpi.png` | Cambios en LFPR y HPI | **Figura principal del efecto** |
| `panel_controles.png` | Homeownership y Tax Rate | Variables de control |

---

### CATEGORÍA 4: Contexto y Controles

| Archivo | Variable | Propósito |
|---------|----------|-----------|
| `homeownership_pre.png` | Tasa de propietarios | Exposición al tratamiento |
| `homeownership_evolution.gif` | Evolución homeownership | Dinámica temporal |
| `taxrate_pre.png` | Tasa impositiva | Variable de control |
| `population_1995.png` | Población estatal | Pesos en regresiones |

---

## 🖼️ Mapas Recomendados por Contexto

### Para Presentación de Resultados (15 min):
1. **Slide 1**: `panel_lfpr_hpi_pre.png` → "Establecer baseline"
2. **Slide 2**: `panel_lfpr_3periodos.png` → "Mostrar evolución"
3. **Slide 3**: `panel_cambios_lfpr_hpi.png` → "Revelar efecto"
4. **Slide 4 (online)**: Mostrar GIFs animados

### Para Paper/Reporte Escrito:
- **Figura 1**: `panel_lfpr_3periodos.png`
- **Figura 2**: `panel_cambios_lfpr_hpi.png`
- **Figura Apéndice A1**: `panel_controles.png`
- **Figura Apéndice A2**: `lfpr_change_pre_post.png`

### Para Reporte Interactivo (HTML):
- Incluir todos los GIFs
- Permitir toggle entre mapas estáticos y animados
- Agregar tooltips con valores exactos por estado

---

## 🎨 Interpretación Visual

### Códigos de Color:

#### LFPR (Plasma scale):
```
🟪 Morado oscuro = Baja participación (<62%)
🟨 Amarillo      = Alta participación (>70%)
```

#### House Prices (Magma scale):
```
⬛ Negro   = Precios bajos
🟧 Naranja = Precios medios
⬜ Blanco  = Precios altos
```

#### Cambios (Diverging scale):
```
🔴 Rojo   = Reducción
⚪ Blanco = Sin cambio
🟢 Verde  = Aumento
```

### Símbolos:
- **🔴 Borde rojo grueso**: Texas (estado tratado)
- **⚫ Borde gris fino**: Estados control
- **🔘 Gris sólido**: Datos faltantes

---

## 📈 Narrativa Sugerida para Presentación

### Historia de los Mapas:

**Acto 1: El Contexto (Pre-1997)**
> "Antes de 1997, Texas tenía un LFPR similar al resto de estados (~67%). Los precios de vivienda también eran comparables. Texas NO era un outlier."

**Mostrar**: `panel_lfpr_hpi_pre.png`

---

**Acto 2: La Intervención (1997 y 2003)**
> "En 1997, Texas legalizó Home Equity Loans por primera vez en 121 años. En 2003, expandió el acceso mediante HELOC. Estas reformas permitieron a los propietarios extraer liquidez de sus viviendas."

**Mostrar**: Diagrama de línea de tiempo (no es un mapa)

---

**Acto 3: El Efecto (Post-1997)**
> "Después de las reformas, observamos una divergencia clara. Mientras otros estados mantienen o aumentan su LFPR, Texas muestra una reducción relativa de ~1.5 puntos porcentuales. Este efecto es persistente y estadísticamente significativo."

**Mostrar**: `panel_cambios_lfpr_hpi.png`

---

**Acto 4: El Mecanismo (House Prices)**
> "¿Por qué sucedió esto? Los precios de vivienda aumentaron en todo el país, generando home equity. Pero solo en Texas los propietarios pudieron extraer ese equity fácilmente. Más liquidez → Más consumo → Menos necesidad de trabajar."

**Mostrar**: `hpi_evolution.gif`

---

**Conclusión:**
> "Los mapas confirman visualmente lo que las regresiones demuestran: facilitar el acceso a crédito hipotecario reduce la oferta laboral. Este es un resultado robusto, tanto econométricamente como geográficamente."

---

## 🔍 Patrones Espaciales Interesantes

### Observaciones:

1. **Estados del Sur**: Generalmente tienen LFPR más bajo que estados del Norte
   - Posibles confounders: Industrias, composición demográfica

2. **Estados fronterizos con Texas**:
   - Oklahoma, Louisiana, New Mexico, Arkansas
   - **NO muestran spillovers** significativos
   - Esto fortalece la identificación causal

3. **Coastal states**:
   - California, Florida, Nueva York
   - Tienen alta heterogeneidad en house prices
   - Útiles como controles

4. **Energy states**:
   - Texas, Alaska, Wyoming, North Dakota
   - Exposición a oil price shocks
   - Importante controlar en robustez

---

## 🛠️ Reproducibilidad

### Scripts utilizados:
```bash
# Mapas individuales
Rscript programs/S1_Mapas.R

# Paneles comparativos
Rscript programs/S2_Mapas_Panel_Comparativo.R
```

### Tiempo total de ejecución:
- `S1_Mapas.R`: ~15 minutos
- `S2_Mapas_Panel_Comparativo.R`: ~5 minutos
- **Total**: ~20 minutos

### Requisitos de software:
```r
install.packages(c(
  "sf",          # Spatial data
  "dplyr",       # Data manipulation
  "ggplot2",     # Plotting
  "gganimate",   # Animated plots
  "viridis",     # Color scales
  "haven",       # Read Stata files
  "patchwork",   # Combine plots
  "gifski"       # GIF rendering
))
```

---

## 📁 Estructura de Archivos

```
results/maps/
├── README.md                   # Documentación técnica
├── GUIA_USO_MAPAS.md          # Este archivo
│
├── static/                     # Mapas estáticos (PNG)
│   ├── Individual maps
│   │   ├── lfpr_pre_treatment.png
│   │   ├── lfpr_post_hel.png
│   │   ├── lfpr_post_heloc.png
│   │   ├── lfpr_change_pre_post.png
│   │   ├── hpi_pre_treatment.png
│   │   ├── hpi_post_heloc.png
│   │   ├── homeownership_pre.png
│   │   ├── taxrate_pre.png
│   │   └── population_1995.png
│   │
│   └── Panel comparatives
│       ├── panel_lfpr_3periodos.png      ⭐ PRINCIPAL
│       ├── panel_cambios_lfpr_hpi.png    ⭐ PRINCIPAL
│       ├── panel_lfpr_hpi_pre.png
│       └── panel_controles.png
│
└── animated/                   # Mapas animados (GIF)
    ├── lfpr_evolution.gif
    ├── hpi_evolution.gif
    └── homeownership_evolution.gif
```

---

## 💡 Extensiones Futuras

### Mapas Adicionales Sugeridos:

1. **Por demografía**:
   - LFPR por género (hombres vs mujeres)
   - LFPR por edad (jóvenes vs prime-age vs mayores)
   - LFPR por educación

2. **Robustez espacial**:
   - Destacar estados fronterizos
   - Excluir energy states
   - Analizar por región (South, West, etc.)

3. **Nivel condado**:
   - Usar `county_level_variables.dta`
   - Border discontinuity design
   - Mayor granularidad espacial

4. **Extensión temporal**:
   - Extender hasta 2020
   - Ver efecto de crisis 2008
   - COVID-19 shock

---

## 📚 Referencias Metodológicas

### Visualización espacial:
- Wickham, H. (2016). *ggplot2: Elegant Graphics for Data Analysis*
- Pebesma, E. (2018). "Simple Features for R: Standardized Support for Spatial Vector Data"

### Causal inference con datos espaciales:
- Abadie, A., et al. (2015). "Comparative Politics and the Synthetic Control Method"
- Athey, S., & Imbens, G. (2017). "The State of Applied Econometrics: Causality and Policy Evaluation"

---

## ✅ Checklist de Uso

Antes de usar los mapas en tu presentación/paper:

- [ ] Verificar que Texas está resaltado claramente (borde rojo)
- [ ] Confirmar que escalas de colores son consistentes entre mapas comparables
- [ ] Asegurar que títulos y leyendas son legibles al tamaño final
- [ ] Incluir caption con fuente de datos
- [ ] Referenciar número de figura en texto
- [ ] Explicar interpretación en el texto/narración
- [ ] Verificar que valores coinciden con tablas de regresión

---

## 🎓 Contacto

**Autor**: Angel Samuel Suesca Rios
**Email**: ssuescario@eafit.edu.co
**Institución**: Universidad EAFIT - Maestría en Economía
**Fecha**: Octubre 2025

---

**¡Los mapas están listos para usar en tu presentación, reporte, o paper!** 🎉
