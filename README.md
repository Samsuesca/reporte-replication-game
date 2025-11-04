# 🚀 Labor Market Effects of Credit Constraints - Replication Package

**Paper:** Labor Market Effects of Credit Constraints: Evidence from a Natural Experiment
**Autores:** Anil Kumar y Che-Yuan Liang
**Journal:** American Economic Journal: Economic Policy (2024)
**Autor Replicación:** Samuel Suesca Rios
**Fecha:** Octubre 2025

[![Replication Status](https://img.shields.io/badge/Replication-96%25-brightgreen)](REPLICATION_TRACKER.csv)
[![Stata](https://img.shields.io/badge/Stata-17%2B-blue)](https://www.stata.com/)
[![R](https://img.shields.io/badge/R-4.1%2B-276DC3)](https://www.r-project.org/)

---

## 🌟 Reporte Interactivo Web

**📊 Accede al reporte completo** con visualizaciones interactivas, análisis de datos y documentación detallada.

### Inicio Rápido (5 minutos):

```bash
cd reporte
./iniciar_servidor.sh
```

El servidor se abrirá automáticamente en tu navegador en `http://localhost:8000`

**Contenido del Reporte (10 tabs interactivos):**
1. **📋 Overview** - Historia del paper y contexto del experimento natural
2. **💾 Conjuntos de Datos** - Descripción de los 4 datasets utilizados
3. **🔬 Metodología** - Explicación detallada de DID, SCM, Elastic Net y MC-NNM
4. **📊 EDA y Calidad** - Análisis exploratorio completo con:
   - Estadísticas descriptivas por estado/grupo
   - Análisis de valores faltantes y outliers
   - Test de parallel trends
   - Balance pre-tratamiento con significancia estadística
5. **🗺️ Mapas** - Visualizaciones geográficas (LISA, evolución temporal, distancias)
6. **📈 Resultados** - Gráficos interactivos de efectos estimados con Plotly
7. **🔬 Reproducibilidad** - Análisis de robustez y sensitivity checks
8. **✅ Tracker** - Estado detallado de replicación (25/26 items)
9. **🎯 Profundización** - Extensiones propuestas y análisis adicionales

### Alternativa Manual:

```bash
cd reporte
python3 -m http.server 8000
# Abrir en navegador: http://localhost:8000
```

⚠️ **Importante:** El reporte usa `fetch()` para cargar contenido dinámicamente. **Debe ejecutarse desde un servidor HTTP** (no abrir directamente el archivo `index.html`).

---

## 📁 Estructura del Repositorio

```
trabajo/
├── 📊 reporte/                    # ⭐ REPORTE INTERACTIVO WEB
│   ├── index.html                 # Página principal con navegación por tabs
│   ├── iniciar_servidor.sh       # Script para iniciar servidor local
│   ├── partials/                  # Contenido de cada tab (carga dinámica)
│   │   ├── overview.html
│   │   ├── datasets.html
│   │   ├── metodologia.html
│   │   ├── eda.html
│   │   ├── mapas.html
│   │   ├── resultados.html
│   │   ├── reproducibilidad.html
│   │   ├── tracker.html
│   │   └── extensiones.html
│   ├── css/styles.css            # Estilos profesionales y responsive
│   ├── js/
│   │   ├── scripts.js            # Navegación y renderizado de gráficos
│   │   └── embedded_data.js      # Datos generados desde Stata
│   └── images/maps/              # Mapas estáticos y GIFs animados
│
├── 💾 data/                       # Datos procesados listos para análisis
│   ├── state_year_panel_dataset.dta        # ⭐ Dataset principal (50 estados × 16 años)
│   ├── basic_cps_IPUMS_lfp_by_group.dta   # Por demografía (género, edad, educación)
│   ├── county_level_variables.dta          # Análisis a nivel condado
│   ├── data_for_Matrix_Completion.csv      # Input para MC-NNM
│   ├── R_mcpanel_results/                  # Resultados pre-computados
│   └── raw data/                           # Datos originales sin procesar
│
├── 📜 programs/                   # Scripts de análisis econométrico
│   ├── 00_quick_start.do          # ⭐ INICIO RÁPIDO (15 min)
│   ├── Master.do                   # Replicación completa (2-3 horas)
│   ├── config.do                   # Instalación automática de paquetes Stata
│   ├── Figure 1, A1 Table 2, 3.do # DID con regresión
│   ├── Figure 2A, 2B, 4A, 4B...do # Synthetic Control Method (ADH)
│   ├── Figure 3.do                 # Placebos y validación
│   ├── Figure 5, A7, A8 Table 6.do# Matrix Completion
│   ├── Table 4.do                  # Heterogeneidad por grupos
│   ├── EDA_para_HTML.do           # Genera datos para reporte web
│   ├── EDA_calidad_datos.do       # Análisis de calidad de datos
│   ├── mcpanel_v2.R               # Matrix Completion en R
│   ├── S1_Mapas.R                 # Mapas geográficos estáticos
│   ├── S2_Mapas_Panel_Comparativo.R # Paneles comparativos
│   ├── S3_Mapas_LISA.R            # Análisis espacial (Moran's I)
│   ├── S4_Synthetic_Control_Espacial.R # SCM con pesos geográficos
│   └── stata_ado_files/           # Comandos auxiliares (.ado)
│
├── 📈 results/                    # Outputs generados
│   ├── eda/                       # Análisis exploratorio
│   │   ├── tables/                # CSVs con estadísticas descriptivas
│   │   ├── data_quality/          # Análisis de completitud y outliers
│   │   └── figures/               # Gráficos principales
│   ├── maps/                      # Visualizaciones geográficas
│   │   ├── static/                # Mapas PNG estáticos
│   │   └── animated/              # Evolución temporal (GIFs)
│   └── synthetic_control/         # Resultados de SCM espacial
│
├── 📚 Documentación
│   ├── README.md                  # Este archivo
│   ├── GUIA_EXPLORACION.md        # ⭐ Guía paso a paso (30 min - varios días)
│   ├── PREGUNTAS_INVESTIGACION.md # 20+ extensiones propuestas
│   ├── REPLICATION_TRACKER.csv    # Estado de cada figura/tabla (96%)
│   ├── INSTRUCCIONES.md           # Setup inicial del workspace
│   ├── MAPAS_GENERADOS_RESUMEN.md # Documentación de mapas
│   └── SOLUCION_CORS.md           # Troubleshooting para servidor web
│
└── 🛠️ Utilidades
    ├── setup_workspace.sh         # Configuración inicial
    ├── embed_data.py              # Genera embedded_data.js desde CSVs
    └── verificar_integracion_mapas.sh # Verifica mapas en HTML
```

---

## 📊 ESTADO DE LA REPLICACIÓN

**Tasa de Éxito: 96% (25/26 ítems replicados)**

| Estatus | Cantidad | Porcentaje |
|---------|----------|------------|
| ✅ Replicado | 25 | 96% |
| ⚠️ Faltante | 1 | 4% |
| 🔒 Propietario | 1 | N/A |

**Detalles:**
- Ver `REPLICATION_TRACKER.csv` para estado detallado de cada tabla/figura
- Ver tab "Tracker" en `reporte_completo.html` para visualización interactiva
- Único ítem faltante: Table A2 (comparación homeowners vs renters)

---

## 🎯 INICIO RÁPIDO

Hay tres formas de explorar este paquete de replicación, dependiendo de tu objetivo:

### **Opción 1: Reporte Web Interactivo (⭐ Recomendado - 5 min)**

La forma más rápida de entender el proyecto y sus resultados:

```bash
cd reporte
./iniciar_servidor.sh
```

O alternativamente:
```bash
cd reporte
python3 -m http.server 8000
# Abrir navegador en: http://localhost:8000
```

**Explora los 10 tabs:**
- 📋 **Overview**: Historia completa del experimento natural de Texas
- 💾 **Conjuntos de Datos**: Los 4 datasets y su estructura
- 🔬 **Metodología**: Explicación detallada de cada método econométrico
- 📊 **EDA y Calidad**: Estadísticas, parallel trends, balance tests
- 🗺️ **Mapas**: Visualizaciones geográficas y análisis espacial
- 📈 **Resultados**: Efectos estimados con gráficos interactivos Plotly
- 🔬 **Reproducibilidad**: Robustez y sensitivity analysis
- ✅ **Tracker**: Estado detallado de cada figura/tabla replicada
- 🎯 **Profundización**: Extensiones propuestas para investigación

### **Opción 2: Análisis Rápido en Stata (15 min)**

Para ver los resultados principales en Stata sin replicar todo:

```stata
* 1. Cambiar al directorio del proyecto
cd "/ruta/a/tu/carpeta/trabajo"

* 2. Correr exploración rápida
do "programs/00_quick_start.do"
```

**Este script muestra:**
- ✅ Estructura del panel (50 estados × 16 años)
- ✅ Gráfico LFPR: Texas vs promedio de controles
- ✅ Estimación DID básica (-1.27 pp)
- ✅ Test de parallel trends pre-tratamiento
- ✅ Comparación de medias pre/post
- ✅ Heterogeneidad por género

### **Opción 3: Replicación Completa (2-3 horas)**

Para replicar todas las figuras y tablas del paper:

```stata
* 1. Cambiar al directorio
cd "/ruta/a/tu/carpeta/trabajo"

* 2. Primera vez: instalar paquetes necesarios
do "programs/config.do"

* 3. Ejecutar replicación completa
do "programs/Master.do"
```

**Genera (96% de replicación exitosa):**
- ✅ Todas las figuras: 1, 2A-B, 3, 4A-B, 5, A1-A9
- ✅ Todas las tablas: 2, 3, 4, 5, 6, A1
- ⚠️ Table A2 no replicada (requiere datos propietarios PSID)
- 📄 Logs detallados de cada script

---

## 📚 RECURSOS DE APRENDIZAJE

### **Documentación Incluida:**

| Archivo | Contenido | Para quién |
|---------|-----------|------------|
| **`GUIA_EXPLORACION.md`** | Guía detallada paso a paso con código comentado y ejercicios | Principiantes |
| **`PREGUNTAS_INVESTIGACION.md`** | 20+ extensiones propuestas para profundizar el análisis | Investigadores |
| **`REPLICATION_TRACKER.csv`** | Estado de cada figura/tabla con notas de implementación | Replicadores |
| **`reporte/index.html`** | Reporte web interactivo con toda la metodología explicada | Todos |

### **Ruta de Aprendizaje Sugerida:**

**🌱 Nivel Básico (2-3 días)**
```
Día 1: Contexto y DID
  1. Ver reporte web (tab Overview + Metodología)
  2. Leer introducción del paper original
  3. Correr 00_quick_start.do en Stata
  4. Entender qué es DID y parallel trends

Día 2: Synthetic Control
  5. Replicar Figure 1 y Table 3 (DID)
  6. Estudiar por qué DID puede fallar
  7. Aprender Synthetic Control Method
  8. Replicar Figure 2A-B y Table 5
```

**🌿 Nivel Intermedio (2-3 días adicionales)**
```
Día 3: Validación y Robustez
  9. Entender inferencia con placebos
  10. Replicar Figure 3 (placebos)
  11. Explorar heterogeneidad (Table 4)
  12. Analizar por género, edad, educación

Día 4: Métodos Avanzados
  13. Entender Matrix Completion (MC-NNM)
  14. Comparar 4 métodos (Table 6)
  15. Ver análisis espacial (mapas)
```

**🌳 Nivel Avanzado (flexible)**
```
Semana 2+: Extensiones Propias
  16. Elegir 1-2 extensiones de PREGUNTAS_INVESTIGACION.md
  17. Implementar análisis propios
  18. Documentar hallazgos
  19. (Opcional) Crear pull request con mejoras
```

---

## 🔬 MÉTODOS IMPLEMENTADOS

### **1. Difference-in-Differences (DID)**
- **Script:** `Figure 1, A1 Table 2, 3.do`
- **Tabla:** 3
- **Supuesto clave:** Parallel trends

### **2. Synthetic Control Method (SCM-ADH)**
- **Script:** `Figure 2A, 2B, 4A, 4B, A2, A3, A4, A5, A6 Table 5.do`
- **Figuras:** 2A-B, 3, 4A-B
- **Tabla:** 5
- **Ventaja:** No requiere parallel trends

### **3. SCM con Elastic Net**
- **Script R:** `mcpanel_v2.R`
- **Tabla:** 6
- **Ventaja:** Relaja restricciones de SCM-ADH

### **4. Matrix Completion (MC-NNM)** ⭐ Método preferido
- **Script R:** `mcpanel_v2.R`
- **Tabla:** 6
- **Ventaja:** Mejor ajuste pre-tratamiento

---

## 📊 RESULTADOS PRINCIPALES

### **Hallazgo Central:**
Facilitar acceso a crédito hipotecario **redujo** la participación laboral:

```
Efecto promedio (1998-2007):
  - DID:             -1.27 pp
  - SCM-ADH:         -1.01 pp
  - Elastic Net:     -1.54 pp
  - MC-NNM:          -1.19 pp ⭐

Por período:
  - 1998-2003 (solo HEL):      -0.8 pp
  - 2004-2007 (HEL + HELOC):   -1.8 pp
```

### **Heterogeneidad (Table 4):**
Efectos más grandes en:
- Mujeres (vs hombres)
- Prime-age 25-54 (vs 55+)
- Educación universitaria
- Minorías (vs blancos)

---

## 🛠️ SOFTWARE REQUERIDO

### **Mínimo (para exploración básica):**
- Stata 15+ 
- Los datos ya están procesados

### **Completo (para replicación total):**
- Stata 17+
- R 4.1+ con paquetes:
  - `MCPanel`
  - `glmnet`
  - `ggplot2`
  - `foreign`

**Nota:** Puedes usar los resultados R pre-computados si no tienes R instalado.

---

## 📝 ESTRUCTURA DE LOS DATOS

### **Dataset Principal:** `state_year_panel_dataset.dta`

```
Dimensiones: 50 estados × 16 años = 800 observaciones
Período: 1992-2007

Variables clave:
- lfpr:      Labor Force Participation Rate (outcome)
- texas:     =1 si estado es Texas (tratado)
- post1997:  =1 si año ≥ 1998 (post-HEL)
- post2003:  =1 si año ≥ 2004 (post-HELOC)
- lnrahem:   log(salario real)
- sttaxr:    tasa impuestos
- lnhpifhfa: log(house price index)
- beapop:    población (para ponderación)
```

### **Dataset por Grupos:** `basic_cps_IPUMS_lfp_by_group.dta`

```
Dimensiones: Estado × Año × Género × Edad × Raza × Educación

Para análisis de heterogeneidad:
- ¿Mujeres u hombres respondieron más?
- ¿Jóvenes o viejos?
- ¿Educados o no?
```

---

## 🎓 EJERCICIOS SUGERIDOS

### **Nivel Básico:**
1. Graficar LFPR de Texas vs 3 estados control específicos
2. Calcular DID "a mano" (sin regresión)
3. Probar diferentes períodos pre/post

### **Nivel Intermedio:**
4. Construir synthetic control "a mano" (con 5 estados)
5. Hacer placebos para 3 estados control
6. Analizar heterogeneidad por edad

### **Nivel Avanzado:**
7. Implementar Elastic Net desde cero
8. Explorar mecanismos (house prices)
9. Probar robustez con diferentes donors pools

---

## 🐛 TROUBLESHOOTING

### **Problema:** "file not found"
```stata
* Verificar directorio actual
pwd

* Debe mostrar: .../ReplicationGames/trabajo
* Si no, cambiar:
cd "/Users/angelsamuelsuescarios/.../trabajo"
```

### **Problema:** "command synth not found"
```stata
* Opción 1: Agregar path a ado files
adopath + "programs/stata_ado_files"

* Opción 2: Instalar desde SSC
ssc install synth
```

### **Problema:** "R script fails"
```stata
* No es necesario correr R
* Usar resultados pre-computados:
copy "data/R_mcpanel_results/mcpanel.dta" ///
     "results/mcpanel.dta", replace
```

---

## 📧 CONTACTO Y AYUDA

### **Recursos oficiales:**
- Paper: https://doi.org/10.1257/pol.20200683
- Replication data: https://doi.org/10.3886/E192289V1

### **Para aprender más:**
- Synthetic Control: Abadie, Diamond & Hainmueller (2010, 2015)
- Matrix Completion: Athey et al. (2021)
- Inferencia con 1 cluster: Conley & Taber (2011)

---

## 🗺️ VISUALIZACIONES GEOGRÁFICAS

Este paquete incluye análisis espacial avanzado no presente en el paper original:

### **Mapas Generados:**

**📍 Mapas Estáticos** (`results/maps/static/`)
- LFPR por estado (pre-tratamiento, post-HEL, post-HELOC)
- Cambios en LFPR (diferencias pre-post)
- House Price Index por estado
- Tasa de homeownership
- Variables de control (tax rate, población)

**🎬 Animaciones GIF** (`results/maps/animated/`)
- Evolución de LFPR 1992-2007
- Evolución de HPI 1992-2007
- Evolución de homeownership

**📊 Análisis Espacial** (LISA - Local Indicators of Spatial Association)
- Moran's I para detectar clustering espacial
- Mapas de autocorrelación local
- Identificación de hot spots y cold spots

**🎯 Synthetic Control Espacial** (`programs/S4_Synthetic_Control_Espacial.R`)
- SCM con pesos geográficos (distancia a Texas)
- Comparación con SCM estándar
- Validación de robustez geográfica

### **Generación de Mapas:**

```r
# Mapas básicos
Rscript programs/S1_Mapas.R

# Paneles comparativos
Rscript programs/S2_Mapas_Panel_Comparativo.R

# Análisis LISA
Rscript programs/S3_Mapas_LISA.R

# Synthetic Control espacial
Rscript programs/S4_Synthetic_Control_Espacial.R
```

Ver `results/maps/README.md` para documentación completa.

---

## ✅ CHECKLIST DE PROGRESO

**Fase 1: Exploración Inicial**
- [ ] Exploré el reporte web interactivo (`reporte/index.html`)
- [ ] Leí el abstract y la introducción del paper original
- [ ] Entendí el experimento natural de Texas (1997/2003)
- [ ] Revisé la estructura del panel de datos (50 estados × 16 años)

**Fase 2: Métodos Básicos**
- [ ] Corrí `00_quick_start.do` exitosamente
- [ ] Entendí qué es Difference-in-Differences (DID)
- [ ] Entendí el supuesto de parallel trends
- [ ] Repliqué Figure 1 y Table 3 (DID)

**Fase 3: Métodos Avanzados**
- [ ] Entendí qué es Synthetic Control Method
- [ ] Repliqué Figure 2A-B y Table 5 (SCM)
- [ ] Entendí inferencia con placebos (Figure 3)
- [ ] Exploré Matrix Completion (MC-NNM)
- [ ] Comparé los 4 métodos (Table 6)

**Fase 4: Análisis Complementarios**
- [ ] Exploré heterogeneidad por grupos (Table 4)
- [ ] Revisé mapas geográficos en el reporte
- [ ] Analicé calidad de datos (valores faltantes, outliers)
- [ ] Revisé `REPLICATION_TRACKER.csv`

**Fase 5: Extensiones**
- [ ] Elegí 1-2 extensiones de `PREGUNTAS_INVESTIGACION.md`
- [ ] Implementé al menos 1 análisis propio
- [ ] Documenté mis hallazgos

---

## 🤝 CONTRIBUCIONES

Este repositorio acepta contribuciones. Si encuentras errores, tienes sugerencias de mejora, o has implementado alguna extensión interesante:

1. **Issues**: Reporta bugs o propón mejoras en [GitHub Issues](https://github.com/Samsuesca/reporte-replication-game/issues)
2. **Pull Requests**: Contribuye código o documentación
3. **Extensiones**: Comparte tus análisis adicionales

---

## 📄 CITACIÓN

Si utilizas este paquete de replicación en tu investigación o docencia, por favor cita:

**Paper Original:**
```
Kumar, A., & Liang, C.-Y. (2024). Labor Market Effects of Credit Constraints:
Evidence from a Natural Experiment. American Economic Journal: Economic Policy.
DOI: 10.1257/pol.20200683
```

**Paquete de Replicación:**
```
Suesca Rios, S. (2025). Replication Package: Labor Market Effects of Credit Constraints.
GitHub: https://github.com/Samsuesca/reporte-replication-game
```

---

## 📧 CONTACTO

**Replicador:** Samuel Suesca Rios
**Curso:** Replication Games - Maestría en Economía
**Fecha:** Octubre 2025

Para preguntas o comentarios sobre este paquete de replicación, abre un issue en GitHub.

---

## 📚 REFERENCIAS ADICIONALES

**Papers Metodológicos:**
- Abadie, A., Diamond, A., & Hainmueller, J. (2010). Synthetic Control Methods for Comparative Case Studies. *Journal of the American Statistical Association*.
- Abadie, A., Diamond, A., & Hainmueller, J. (2015). Comparative Politics and the Synthetic Control Method. *American Journal of Political Science*.
- Athey, S., Bayati, M., Doudchenko, N., Imbens, G., & Khosravi, K. (2021). Matrix Completion Methods for Causal Panel Data Models. *Journal of the American Statistical Association*.
- Conley, T. G., & Taber, C. R. (2011). Inference with "Difference in Differences" with a Small Number of Policy Changes. *The Review of Economics and Statistics*.

**Datos Originales:**
- Kumar, A., & Liang, C.-Y. (2024). Replication Data for: Labor Market Effects of Credit Constraints. *American Economic Association* [publisher], Inter-university Consortium for Political and Social Research [distributor]. DOI: 10.3886/E192289V1

---

**¡Buena suerte con la replicación!** 🎉
