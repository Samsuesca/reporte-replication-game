# 🗺️ Mapas - Replicación Kumar & Liang (2024)

## Labor Market Effects of Credit Constraints: Evidence from a Natural Experiment

---

## 📁 Estructura de Archivos

```
maps/
├── static/          # Mapas estáticos (PNG, 300 DPI)
│   ├── lfpr_*.png   # Labor Force Participation Rate
│   ├── hpi_*.png    # House Price Index
│   ├── homeownership_pre.png
│   ├── taxrate_pre.png
│   └── population_1995.png
│
└── animated/        # Mapas animados (GIF)
    ├── lfpr_evolution.gif
    ├── hpi_evolution.gif
    └── homeownership_evolution.gif
```

---

## 🎯 Mapas Principales

### 1. **Labor Force Participation Rate (LFPR)** - Variable Dependiente

#### Mapas Estáticos:
- **`lfpr_pre_treatment.png`**: Promedio 1992-1997 (antes de reforma)
- **`lfpr_post_hel.png`**: Promedio 1998-2003 (después de HEL)
- **`lfpr_post_heloc.png`**: Promedio 2004-2007 (después de HELOC)
- **`lfpr_change_pre_post.png`**: Cambio entre pre y post tratamiento

**Insight clave**: Texas muestra una reducción relativa en LFPR después de las reformas de 1997 y 2003, mientras otros estados mantienen o aumentan su participación laboral.

#### Mapa Animado:
- **`lfpr_evolution.gif`**: Evolución año a año (1992-2007)
  - Permite ver la dinámica temporal del efecto
  - Texas resaltado con borde rojo

---

### 2. **House Price Index (HPI)** - Mecanismo Principal

#### Mapas Estáticos:
- **`hpi_pre_treatment.png`**: Índice promedio 1992-1997
- **`hpi_post_heloc.png`**: Índice promedio 2004-2007

**Insight clave**: Los precios de vivienda aumentan en Texas post-reforma, generando más home equity extraíble. Este es el mecanismo principal mediante el cual HEL/HELOC afectan LFPR.

#### Mapa Animado:
- **`hpi_evolution.gif`**: Evolución precios 1992-2007
  - Muestra boom inmobiliario pre-crisis 2008
  - Texas participa del boom nacional

---

### 3. **Homeownership Rate** - Variable Moderadora

#### Mapa Estático:
- **`homeownership_pre.png`**: Tasa de propietarios 1992-1997

**Insight clave**: Solo los propietarios de vivienda pueden beneficiarse de HEL/HELOC. Estados con mayor homeownership rate tienen mayor "exposición" potencial al tratamiento.

#### Mapa Animado:
- **`homeownership_evolution.gif`**: Evolución 1992-2007

---

### 4. **Mapas de Contexto**

- **`taxrate_pre.png`**: Tasa impositiva estatal promedio 1992-1997
  - Variable de control importante
  - Texas tiene impuestos relativamente bajos

- **`population_1995.png`**: Población estatal (millones de habitantes)
  - Usada como peso en regresiones ponderadas
  - Muestra heterogeneidad en tamaño de estados

---

## 📊 Lectura de los Mapas

### Colores:
- **Mapas LFPR**: Escala plasma (amarillo = alto, morado = bajo)
- **Mapas HPI**: Escala magma (claro = alto, oscuro = bajo)
- **Mapa de cambio LFPR**:
  - 🔴 Rojo = Reducción en LFPR
  - 🟢 Verde = Aumento en LFPR
  - ⚪ Blanco = Sin cambio

### Símbolos:
- **Borde rojo grueso**: Texas (estado tratado)
- **Gris**: Datos faltantes

---

## 🔬 Interpretación Causal

### Parallel Trends (Pre-1997):
Los mapas muestran que Texas no era un outlier antes de 1997. Su LFPR seguía tendencias similares al resto de US.

### Efecto del Tratamiento (Post-1997):
Después de las reformas de 1997 (HEL) y 2003 (HELOC), Texas muestra:
- ⬇️ Reducción relativa en LFPR (~1.5 puntos porcentuales)
- ⬆️ Aumento en precios de vivienda (similar a otros estados)
- El efecto es **persistente**: no desaparece rápidamente

### Mecanismo:
```
HEL/HELOC legal → Más equity extraíble → Más liquidez disponible
→ Wealth effect domina → Menor oferta laboral
```

---

## 📈 Uso de los Mapas

### En Presentaciones:
1. Usar mapas estáticos para slides
2. Comenzar con `lfpr_pre_treatment.png` (establecer baseline)
3. Mostrar `lfpr_change_pre_post.png` (revelar efecto)
4. Usar GIFs en versión digital/online

### En el Reporte:
- Incluir mapas estáticos en la sección de resultados
- Referenciar GIFs en versión interactiva (HTML)

### Para Robustez:
- Comparar patrones espaciales con otros shocks (oil prices, etc.)
- Verificar que estados fronterizos no tengan spillovers

---

## 🛠️ Reproducibilidad

### Script utilizado:
```r
source("programs/S1_Mapas.R")
```

### Requisitos:
- R 4.1+
- Paquetes: `sf`, `dplyr`, `ggplot2`, `gganimate`, `viridis`, `haven`
- Shapefile: `data/cb_2018_us_state_5m/`
- Panel: `data/state_year_panel_dataset.dta`

### Tiempo de ejecución:
- Mapas estáticos: ~2 min
- GIFs animados: ~3-5 min cada uno
- **Total**: ~10-15 minutos

---

## 📚 Referencias

- **Shapefile**: U.S. Census Bureau Cartographic Boundary Files (2018)
- **Datos LFPR**: Bureau of Labor Statistics - Local Area Unemployment Statistics (BLS-LAUS)
- **Datos HPI**: Federal Housing Finance Agency (FHFA)
- **Paper**: Kumar, A., & Liang, C.-Y. (2024). Labor Market Effects of Credit Constraints: Evidence from a Natural Experiment. *American Economic Journal: Economic Policy*, 16(2), 201-238.

---

## 💡 Próximos Pasos

### Extensiones sugeridas:
1. **Mapas a nivel condado**: Usar `contiguous_countypairs_tx_border_states.dta`
2. **Heterogeneidad demográfica**: Mapas separados por género, edad, educación
3. **Spillovers espaciales**: Destacar estados fronterizos con Texas
4. **Análisis post-2007**: Extender hasta 2020 para ver efecto de crisis

---

**Generado**: Octubre 2025
**Autor**: Angel Samuel Suesca Rios
**Contacto**: ssuescario@eafit.edu.co
