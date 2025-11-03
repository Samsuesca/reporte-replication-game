# 🔍 GUÍA COMPLETA DE EXPLORACIÓN DEL REPLICATION PACKAGE

**Paper:** Labor Market Effects of Credit Constraints: Evidence from a Natural Experiment  
**Autores:** Anil Kumar y Che-Yuan Liang  
**Publicación:** American Economic Journal: Economic Policy 2024

---

## 📚 FASE 1: ENTENDER EL CONTEXTO (30 min)

### **1.1 Lee el Paper (Resumen Ejecutivo)**

**Pregunta de investigación:**
¿Qué efecto tuvo facilitar el acceso a crédito hipotecario sobre vivienda en la participación laboral?

**Experimento natural:**
- **1997**: Texas permite Home Equity Loans (HEL) y cash-out refinancing
- **2003**: Texas permite Home Equity Lines of Credit (HELOC)
- **Antes de 1997**: Texas prohibía usar vivienda como colateral para préstamos no-habitacionales

**Resultado principal:**
- ⬇️ **Reducción de 1.2 puntos porcentuales** en tasa de participación laboral (LFPR)
- Efecto persistente durante 10 años (1997-2007)

**Implicaciones:**
Más acceso a crédito → Más consumo + **Menos trabajo** (leisure es un bien normal)

---

## 🗂️ FASE 2: EXPLORAR LA ESTRUCTURA DE DATOS (1 hora)

### **2.1 Dataset Principal: `state_year_panel_dataset.dta`**

Este es el corazón del análisis. Contiene:

```
Estructura: Panel de 50 estados × 16 años (1992-2007)
Observaciones: 800 (50 × 16)
```

**Variables clave:**

| Variable | Descripción | Uso |
|----------|-------------|-----|
| `statefips` | Código FIPS del estado (48 = Texas) | Identificador |
| `year` | Año (1992-2007) | Tiempo |
| `lfpr` | Labor Force Participation Rate | **Outcome principal** |
| `texas` | =1 si es Texas | Tratamiento |
| `post1997` | =1 si año ≥ 1998 | Período post-HEL |
| `post2003` | =1 si año ≥ 2004 | Período post-HELOC |
| `lnrahem` | log(salario real manufactura) | Control económico |
| `sttaxr` | Tasa de impuestos estatales | Control fiscal |
| `lnhpifhfa` | log(índice precio vivienda) | Mecanismo |
| `beapop` | Población del estado | Ponderación |
| `age`, `female`, `married`, `child` | Demografía | Controles |
| `white`, `collegeplus` | Demografía | Controles |
| `sharemining` | % empleo en minería | Proxy energía |

**Cómo explorarlo:**

```stata
use "data/state_year_panel_dataset.dta", clear

* Ver estructura
describe
summarize

* Ver Texas vs resto antes/después
tab texas year if year>=1995 & year<=2000

* Gráfico simple LFPR
twoway (line lfpr year if texas==1, lcolor(red) lwidth(thick)) ///
       (line lfpr year if statefips==6, lcolor(blue)) ///
       (line lfpr year if statefips==36, lcolor(green)), ///
       xline(1997 2003, lpattern(dash)) ///
       legend(label(1 "Texas") label(2 "California") label(3 "New York")) ///
       title("LFPR: Texas vs Comparadores") ///
       ytitle("LFPR (%)") xtitle("Año")
```

### **2.2 Dataset por Grupos: `basic_cps_IPUMS_lfp_by_group.dta`**

Para análisis de **heterogeneidad** (Tabla 4).

```
Estructura: Estado × Año × Grupos demográficos
Dimensiones: género × edad × raza × educación
```

**Variables adicionales:**

| Variable | Valores | Descripción |
|----------|---------|-------------|
| `female` | 0/1 | Género |
| `agegrp3cat` | 1,2,3 | 1=<25, 2=25-54 (prime), 3=55+ |
| `race4cat` | 1,2,3,4 | 1=White, 2=Black, 3=Hispanic, 4=Other |
| `educ4cat` | 1,2,3,4 | Nivel educativo |
| `weight_all` | Numérico | Peso del grupo |
| `inlf` | 0-100 | % en labor force (outcome) |

**Exploración:**

```stata
use "data/basic_cps_IPUMS_lfp_by_group.dta", clear

* ¿Quiénes respondieron más fuerte al tratamiento?
collapse (mean) inlf [w=weight_all], by(texas post1997 female)
reshape wide inlf, i(female post1997) j(texas)
gen diff = inlf1 - inlf0
list
```

### **2.3 Datos para Matrix Completion**

**Archivo 1: `data_for_Matrix_Completion.csv`**
- Matriz Y (outcomes): 50 estados × 28 años
- Cada fila = un estado
- Cada columna = LFPR de un año
- **Estado 48 (Texas) = primera fila**

**Ejemplo de la estructura:**
```
statefips, lfpr1980, lfpr1981, ..., lfpr2007
48,       66.04,    66.90,    ..., 65.73    <- TEXAS (tratado)
1,        59.01,    58.56,    ..., 61.14    <- Alabama
2,        71.01,    71.62,    ..., 70.75    <- Alaska
...
```

**Archivo 2: `treat_matrix_for_Matrix_Completion.csv`**
- Matriz de tratamiento (0/1)
- 1 = observación post-tratamiento para Texas
- 0 = todo lo demás

**Exploración en R:**

```r
# Leer datos
Y <- read.csv("data/data_for_Matrix_Completion.csv")
treat <- read.csv("data/treat_matrix_for_Matrix_Completion.csv")

# Ver dimensiones
dim(Y)  # 50 estados × 29 columnas (1 ID + 28 años)

# Texas (fila 1)
plot(1980:2007, as.numeric(Y[1, 2:29]), type="l", 
     main="LFPR de Texas 1980-2007",
     xlab="Año", ylab="LFPR", col="red", lwd=2)
abline(v=c(1997, 2003), lty=2)
```

---

## 🔬 FASE 3: EXPLORAR LOS MÉTODOS (2-3 horas)

### **3.1 Difference-in-Differences (DID) - Tabla 3**

**Script:** `programs/Figure 1, A1 Table 2, 3.do`

**Especificación básica:**
```stata
reg lfpr texas_post1997to2003 texas_post2003 ///
    i.statefips i.year [w=beapop], robust cluster(statefips)
```

**Componentes:**
- `texas_post1997to2003`: Efecto 1998-2003 (solo HEL)
- `texas_post2003`: Efecto 2004-2007 (HEL + HELOC)
- `i.statefips`: Fixed effects por estado
- `i.year`: Fixed effects por año
- `[w=beapop]`: Ponderado por población
- `cluster(statefips)`: Errores robustos agrupados por estado

**Reto del DID:**
⚠️ **Parallel trends assumption**: ¿Texas hubiera seguido la misma tendencia que otros estados sin el tratamiento?

**Exploración sugerida:**

```stata
use "data/state_year_panel_dataset.dta", clear

* Crear variables de tratamiento
gen texas = (statefips==48)
gen post1997 = (year>=1998)
gen texas_post = texas * post1997

* DID más simple
reg lfpr texas_post i.statefips i.year [w=beapop], robust cluster(statefips)

* Ver coeficiente
di "Efecto DID: " _b[texas_post] " puntos porcentuales"

* Test de trends paralelos (pre-trends)
* ¿Texas tenía tendencia diferente antes de 1997?
xi: reg lfpr i.texas*i.year if year<1997 [w=beapop], robust
testparm _ItexXyear_*
```

### **3.2 Synthetic Control Method (SCM) - Tabla 5, Figuras 2-3**

**Script:** `programs/Figure 2A, 2B, 4A, 4B, A2, A3, A4, A5, A6 Table 5.do`

**Idea central:**
Construir un "Texas sintético" como combinación óptima de otros estados que replica perfectamente el LFPR de Texas antes de 1997.

**Fórmula:**
```
Texas Sintético = w₁×California + w₂×Florida + ... + w₄₉×Wyoming

donde: w_i ≥ 0, Σw_i = 1
```

**Objetivo:** Minimizar la diferencia pre-tratamiento entre Texas real y Texas sintético.

**Código básico:**

```stata
use "data/state_year_panel_dataset.dta", clear

* Usar solo lags pre-tratamiento como predictores
synth lfpr lfpr(1992) lfpr(1993) lfpr(1994) lfpr(1995) lfpr(1996) lfpr(1997), ///
      trunit(48) trperiod(1998) unitnames(stateusps) ///
      keep(synth_output.dta, replace) fig

* Ver pesos
mat list e(W_weights)

* ¿Qué estados contribuyen más a "Texas sintético"?
mat W = e(W_weights)
svmat W, names(weight)
list stateusps weight if weight > 0.01
```

**Exploración de resultados:**

```stata
* Cargar output
use "synth_output.dta", clear

* Calcular efecto
gen effect = _Y_treated - _Y_synthetic

* Gráfico
twoway (line _Y_treated _time, lcolor(red)) ///
       (line _Y_synthetic _time, lcolor(blue) lpattern(dash)), ///
       xline(1997, lpattern(dash)) ///
       legend(label(1 "Texas Real") label(2 "Texas Sintético")) ///
       title("Synthetic Control: Texas vs Sintético")

* Efecto promedio post-tratamiento
sum effect if _time >= 1998
```

**Placebos (Inferencia):**

¿Es el efecto de Texas inusual o podría pasar por casualidad?

```stata
* El script automáticamente hace placebos para los 49 estados control
* Ver Figure 3.do para placebos completos

* Idea: Aplicar SCM a cada estado control (fingiendo que fueron tratados)
* Si Texas tiene el efecto más extremo → significativo
```

### **3.3 Matrix Completion Method (MC-NNM) - Tabla 6**

**Script R:** `programs/mcpanel_v2.R`

**Innovación:** Trata el problema como completar una matriz con valores faltantes.

**Idea intuitiva:**
```
Tenemos matriz Y (50 estados × 28 años):
  - Observado: Todo menos Texas post-1997
  - Missing: Texas post-1997 (counterfactual)
  
Objetivo: Completar la matriz minimizando su complejidad (nuclear norm)
```

**Ventajas sobre SCM-ADH:**
1. ✅ Permite intercepto (sin restricción κ=0)
2. ✅ Mejor ajuste pre-tratamiento (RMSPE más bajo)
3. ✅ Usa toda la estructura de la matriz, no solo pre-treatment

**Exploración de resultados:**

```stata
* Los resultados ya están pre-computados
use "data/R_mcpanel_results/mcpanel.dta", clear

* Ver efectos
list year mcpanel if year >= 1998

* Comparar métodos
twoway (line mcpanel year, lcolor(red)) ///
       (line elasticnet year, lcolor(blue)) ///
       (line DID year, lcolor(green)) ///
       (line ADH year, lcolor(orange)) if year>=1992, ///
       xline(1997 2003, lpattern(dash)) ///
       legend(label(1 "MC-NNM") label(2 "Elastic Net") ///
              label(3 "DID") label(4 "SCM-ADH")) ///
       title("Comparación de Métodos") ///
       ytitle("Efecto en LFPR") xtitle("Año")
```

---

## 📊 FASE 4: REPLICAR RESULTADOS PRINCIPALES (3-4 horas)

### **4.1 Figura 1: Evidencia Visual**

**Objetivo:** Mostrar divergencia entre Texas y resto de US.

```stata
cd "/Users/angelsamuelsuescarios/Documents/Maestria/ReplicationGames/trabajo"
do "programs/Figure 1, A1 Table 2, 3.do"
```

**Output esperado:**
- `results/Figure 1.gph`: Gráfico de series de tiempo
- Muestra LFPR de Texas vs promedio ponderado de resto de US
- Líneas verticales en 1997 y 2003

### **4.2 Tabla 3: Estimaciones DID**

**Resultado clave:**
```
Texas × 1998-2003:  -0.50 a -1.08 pp (dependiendo de spec)
Texas × post-2003:  -1.27 a -2.07 pp
```

**Output:** `results/Table 3.rtf`

### **4.3 Tabla 5: Synthetic Control**

```stata
do "programs/Figure 2A, 2B, 4A, 4B, A2, A3, A4, A5, A6 Table 5.do"
```

**Resultado clave:**
```
Efecto promedio 1998-2007: -1.01 pp
p-valor estandarizado: 0.000
```

**Output:**
- `results/Table 5.rtf`
- `results/Figure 2A.gph`: Texas vs Sintético
- `results/Figure 3.gph`: Placebos

### **4.4 Tabla 6: Matrix Completion**

```stata
* Copiar resultados pre-computados
copy "data/R_mcpanel_results/mcpanel.dta" "results/mcpanel.dta", replace

* Generar tabla
do "programs/Figure 5, A7, A8 Table 6.do"
```

**Resultado clave:**
```
Efecto MC-NNM: -1.19 pp
p-valor: 0.020
Pre-RMSPE: 0.000 (ajuste perfecto)
```

---

## 🎯 FASE 5: ANÁLISIS PROPIOS (Tiempo flexible)

### **5.1 Ejercicios Sugeridos**

#### **Ejercicio 1: Robustez temporal**
¿Qué pasa si cambias el período de análisis?

```stata
use "data/state_year_panel_dataset.dta", clear

* Solo hasta 2005 (antes de crisis)
reg lfpr texas_post1997to2003 texas_post2003 ///
    i.statefips i.year if year<=2005 [w=beapop], robust cluster(statefips)
```

#### **Ejercicio 2: Estados placebo**
¿Qué pasaría si California hubiera sido tratada?

```stata
* Crear tratamiento falso para California (statefips=6)
gen calif = (statefips==6)
gen calif_post = calif * post1997

reg lfpr calif_post i.statefips i.year [w=beapop], robust cluster(statefips)
```

#### **Ejercicio 3: Mecanismos**
¿El efecto opera vía precios de vivienda?

```stata
* Modelo con house prices
reg lfpr texas_post1997to2003 texas_post2003 lnhpifhfa ///
    i.statefips i.year [w=beapop], robust cluster(statefips)

* Comparar coeficientes con/sin lnhpifhfa
```

#### **Ejercicio 4: Heterogeneidad**
¿Quiénes redujeron más su participación laboral?

```stata
use "data/basic_cps_IPUMS_lfp_by_group.dta", clear

* Mujeres vs hombres
bysort female: reg inlf texas_post1997to2003 texas_post2003 ///
    i.statefips i.year [w=weight_all], robust cluster(statefips)
```

### **5.2 Preguntas de Investigación Adicionales**

1. **Dinámica temporal:** ¿El efecto creció con el tiempo o fue inmediato?
2. **Spillovers:** ¿Estados fronterizos con Texas también se vieron afectados?
3. **Crisis 2008:** ¿El efecto persistió después de la crisis?
4. **Ocupaciones:** ¿Qué sectores vieron mayor reducción en LFPR?

---

## 📝 FASE 6: DOCUMENTAR TUS HALLAZGOS

### **6.1 Crear un Reporte**

```markdown
# Mi Replicación del Paper Kumar & Liang (2024)

## Resultados Replicados

| Método | Efecto Original | Mi Estimación | ¿Replica? |
|--------|----------------|---------------|-----------|
| DID    | -1.27          | ??            | ✅/❌      |
| SCM    | -1.01          | ??            | ✅/❌      |
| MC-NNM | -1.19          | ??            | ✅/❌      |

## Extensiones

### 1. [Tu análisis]
- Pregunta
- Método
- Resultado
- Conclusión

## Código
[Link a tu repositorio]
```

---

## 🛠️ HERRAMIENTAS Y TIPS

### **Software Necesario:**

1. **Stata 17+** (para la mayoría del análisis)
2. **R 4.1+** con paquetes:
   - `MCPanel`
   - `glmnet`
   - `ggplot2`
   - `foreign`

### **Troubleshooting Común:**

**Problema 1:** "file not found"
```stata
* Verificar directorio
pwd

* Cambiar si es necesario
cd "/Users/angelsamuelsuescarios/.../trabajo"
```

**Problema 2:** "command synth not found"
```stata
* Instalar synth
ssc install synth

* O usar ado files incluidos
adopath + "programs/stata_ado_files"
```

**Problema 3:** Errores en Matrix Completion
```stata
* Usar resultados pre-computados
copy "data/R_mcpanel_results/mcpanel.dta" "results/mcpanel.dta", replace
```

---

## 📚 RECURSOS ADICIONALES

### **Papers Relacionados:**

1. **Abadie et al. (2010)** - Synthetic Control original
2. **Doudchenko & Imbens (2016)** - SCM con regularización
3. **Athey et al. (2021)** - Matrix Completion para causal inference
4. **Conley & Taber (2011)** - Inferencia con pocos clusters

### **Tutoriales:**

- Synthetic Control: https://mixtape.scunning.com/09-synthetic_control
- Matrix Completion: https://github.com/susanathey/MCPanel
- DID con un cluster: Conley & Taber (2011) appendix

---

## ✅ CHECKLIST DE EXPLORACIÓN

- [ ] Leí el abstract y introduction del paper
- [ ] Entiendo el experimento natural (Texas 1997/2003)
- [ ] Exploré `state_year_panel_dataset.dta`
- [ ] Visualicé LFPR de Texas vs otros estados
- [ ] Entiendo DID básico y sus supuestos
- [ ] Corrí mi primer synthetic control
- [ ] Entiendo la idea de placebos
- [ ] Comparé los 4 métodos (DID, SCM, Elastic Net, MC-NNM)
- [ ] Repliqué Tabla 3 (DID)
- [ ] Repliqué Tabla 5 (SCM)
- [ ] Repliqué Tabla 6 (MC-NNM)
- [ ] Hice al menos 1 análisis propio
- [ ] Documenté mis hallazgos

---

## 🎓 PRÓXIMOS PASOS

1. **Entender profundo:** Leer papers metodológicos (Abadie, Athey, etc.)
2. **Extender:** Aplicar estos métodos a otro natural experiment
3. **Presentar:** Crear slides explicando resultados
4. **Publicar:** Subir código a GitHub con documentación

---

**¡Éxito en tu exploración!** 🚀

Si tienes dudas, revisa:
- `readme.pdf` en carpeta `replicate/`
- Comentarios en los scripts `.do`
- Online appendix del paper
