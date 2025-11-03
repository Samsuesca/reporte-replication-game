# 🔬 PREGUNTAS DE INVESTIGACIÓN Y EXTENSIONES

## Sugerencias para profundizar en el replication package

---

## 📊 CATEGORÍA 1: ROBUSTEZ Y VALIDACIÓN

### **P1: ¿Son los resultados sensibles al período de análisis?**

**Motivación:** La muestra termina en 2007, justo antes de la crisis financiera. ¿Los resultados son estables?

**Código sugerido:**
```stata
use "data/state_year_panel_dataset.dta", clear

* Probar diferentes ventanas
foreach endyear in 2005 2006 2007 {
    reg lfpr texas_post1997to2003 i.statefips i.year ///
        if year<=`endyear' [w=beapop], robust cluster(statefips)
    estimates store model_`endyear'
}

esttab model_*, keep(texas_post1997to2003) ///
    title("Sensibilidad al período final")
```

### **P2: ¿Hay efectos anticipación?**

**Motivación:** Si los hogares anticiparon la reforma, podrían haber ajustado LFPR antes de 1997.

**Código sugerido:**
```stata
* Crear leads
gen texas_1996 = texas * (year==1996)
gen texas_1995 = texas * (year==1995)

reg lfpr texas_1995 texas_1996 texas_post1997to2003 ///
    i.statefips i.year [w=beapop], robust cluster(statefips)

* Si coeficientes de 1995-1996 son significativos → anticipación
```

### **P3: ¿Estados fronterizos tuvieron spillovers?**

**Motivación:** Residentes de estados vecinos podrían mudarse a Texas o ajustar expectativas.

**Estados fronterizos de Texas:**
- Arkansas (5), Louisiana (22), New Mexico (35), Oklahoma (40)

**Código:**
```stata
gen border_state = inlist(statefips, 5, 22, 35, 40)

reg lfpr texas_post border_state##c.post1997 ///
    i.statefips i.year [w=beapop], robust cluster(statefips)
```

---

## 💡 CATEGORÍA 2: MECANISMOS

### **P4: ¿El efecto opera principalmente vía precios de vivienda?**

**Motivación:** Zevelev (2021) mostró que house prices subieron en Texas post-1997.

**Análisis de mediación:**
```stata
* Paso 1: Efecto total
reg lfpr texas_post i.statefips i.year [w=beapop], robust cluster(statefips)
scalar total_effect = _b[texas_post]

* Paso 2: Efecto controlando por house prices
reg lfpr texas_post lnhpifhfa i.statefips i.year [w=beapop], robust cluster(statefips)
scalar direct_effect = _b[texas_post]

* Proporción mediada
di "% mediado por house prices = " ///
   (total_effect - direct_effect) / total_effect * 100
```

### **P5: ¿Hay efectos en el margen intensivo (horas)?**

**Motivación:** El paper se enfoca en participación (margen extensivo). ¿También redujeron horas los que siguieron trabajando?

**Limitación:** BLS no tiene datos confiables de horas a nivel estatal.

**Alternativa:** Usar CPS micro data si tienes acceso.

### **P6: ¿El efecto es más fuerte en hogares con más equity?**

**Motivación:** Solo los homeowners con equity pueden beneficiarse.

**Proxy:** Usar homeownership rate por estado como proxy.

```stata
* Crear proxy de "exposure" al tratamiento
merge m:1 statefips year using "data/homeownership_rates.dta"

gen exposure = texas_post * homeownership_rate

reg lfpr exposure i.statefips i.year [w=beapop], robust cluster(statefips)
```

---

## 👥 CATEGORÍA 3: HETEROGENEIDAD

### **P7: ¿El efecto varía por ciclo de vida?**

**Motivación:** Credit constraints son más binding para jóvenes.

```stata
use "data/basic_cps_IPUMS_lfp_by_group.dta", clear

* Por grupo de edad detallado
forvalues age = 1/3 {
    reg inlf texas_post i.statefips i.year if agegrp3cat==`age' ///
        [w=weight_all], robust cluster(statefips)
    estimates store age_`age'
}

esttab age_*, keep(texas_post) ///
    mtitles("<25" "25-54" "55+")
```

### **P8: ¿Hay diferencias por nivel de deuda existente?**

**Motivación:** Quienes ya tienen mucha deuda pueden no aprovechar HEL.

**Desafío:** Datos de deuda individual no disponibles agregados por estado.

**Proxy:** Usar mortgage debt/income ratio por estado.

### **P9: ¿El efecto es diferente en áreas urbanas vs rurales?**

**Motivación:** House prices y acceso a crédito varían por urbanización.

```stata
use "data/county_level_variables.dta", clear

* Clasificar condados por urbanización
gen urban = (urban_rural_code <= 3)

* DID por tipo de condado
reg lfpr texas_post##c.urban i.countyfips i.year [w=pop], ///
    robust cluster(countyfips)
```

---

## 📈 CATEGORÍA 4: DINÁMICA TEMPORAL

### **P10: ¿El efecto crece o decrece con el tiempo?**

**Motivación:** ¿Es un shock permanente o temporal?

```stata
* Event study specification
forvalues k = -5/10 {
    gen lead_lag_`k' = texas * (year == 1997 + `k')
}

reg lfpr lead_lag_* i.statefips i.year [w=beapop], ///
    robust cluster(statefips)

* Graficar coeficientes
coefplot, keep(lead_lag_*) vertical yline(0) ///
    xline(5.5, lpattern(dash)) ///
    title("Event Study: Dinámica del Efecto")
```

### **P11: ¿Hay diferencia entre HEL y HELOC?**

**Motivación:** HEL es closed-end, HELOC es revolving credit.

**Del paper:** Efecto post-2003 es mayor que pre-2003, sugiriendo que HELOC amplificó el efecto.

**Profundizar:**
```stata
* Comparar directamente
test _b[texas_post2003] = _b[texas_post1997to2003]
```

---

## 🌍 CATEGORÍA 5: COMPARACIONES

### **P12: ¿Otros estados con reformas similares muestran efectos similares?**

**Investigación:** ¿Hubo otros estados con cambios en regulación de home equity?

**Potencial:** Usar esos estados como "quasi-replication".

### **P13: ¿El efecto es comparable a otras expansiones de crédito?**

**Literatura relacionada:**
- Expansión de tarjetas de crédito
- Student loans
- Auto loans

**Análisis:** Comparar magnitud de efectos.

---

## 💰 CATEGORÍA 6: WELFARE Y POLICY

### **P14: ¿El efecto en LFPR compensa el aumento en consumo?**

**Motivación:** Evaluar net welfare effect.

**Cálculo back-of-envelope:**
```
Reducción en earnings = -1.2% LFPR × avg wage × avg hours
Aumento en consumo = ?? (de Abdallah & Lastrapes 2012)

Net effect = Consumo - Earnings + Valor del leisure
```

### **P15: ¿Hay efectos en programas sociales?**

**Motivación:** Si más gente sale de labor force, ¿más uso de welfare programs?

**Datos necesarios:** 
- SNAP/food stamps by state
- Unemployment insurance
- Disability insurance

### **P16: ¿Implicaciones para política de housing finance?**

**Pregunta normativa:** ¿Debe regularse el acceso a home equity?

**Trade-offs:**
- ✅ Pro: Más consumo, insurance contra shocks
- ❌ Con: Menos trabajo, más deuda, riesgo de foreclosure

---

## 🔄 CATEGORÍA 7: MÉTODOS ALTERNATIVOS

### **P17: ¿Qué tan robusto es el synthetic control al donor pool?**

**Experimento:**
```stata
* Excluir diferentes grupos de estados
local exclude_groups "energy_states coastal_states rust_belt"

foreach group of local exclude_groups {
    * Crear lista de estados a excluir
    if "`group'" == "energy_states" {
        local drop_states "22 35 40 49 56" // LA, NM, OK, UT, WY
    }
    if "`group'" == "coastal_states" {
        local drop_states "6 12 36 48" // CA, FL, NY, TX
    }
    
    * Synthetic control excluyendo estos estados
    synth lfpr lfpr(1992) ... if !inlist(statefips, `drop_states'), ///
        trunit(48) trperiod(1998)
        
    estimates store synth_no_`group'
}
```

### **P18: ¿Difference-in-Discontinuities en la frontera?**

**Motivación:** Usar discontinuidad geográfica en la frontera Texas/Oklahoma, Texas/Louisiana, etc.

**Ventaja:** Controla por shocks locales.

```stata
use "data/contiguous_countypairs_tx_border_states.dta", clear

* RDD fuzzy en la frontera
* Tratamiento = estar en Texas
* Running variable = distancia a la frontera

rdrobust lfpr dist_to_border if border_pair==1, c(0) fuzzy(texas)
```

### **P19: ¿Qué pasa con Callaway & Sant'Anna (2021)?**

**Motivación:** Método nuevo para DID con tratamiento escalonado.

**Nota:** Texas tiene tratamiento en 2 momentos (1997 y 2003).

```stata
* Si tienes el paquete csdid
ssc install csdid

csdid lfpr, ivar(statefips) time(year) gvar(first_treat) ///
    method(dripw) wboot reps(100)
```

### **P20: ¿Podemos usar Machine Learning para el synthetic control?**

**Referencias:**
- Athey & Imbens - Matriz Completion (ya implementado)
- Abadie & L'Hour (2021) - Penalized Synthetic Control

**Explorar:** Diferentes penalties (Lasso, Ridge, Elastic Net).

---

## 🔍 CATEGORÍA 8: VALIDACIÓN EXTERNA

### **P21: ¿Los datos micro (PSID) confirman los resultados agregados?**

**Del paper:** Table A2 usa PSID para comparar homeowners vs renters.

**Extensión:**
```stata
use "data/psid_variables_from_cnef.dta", clear

* DID con individual fixed effects
xtreg inlf texas_post i.year, fe cluster(statefips)

* Comparar con estimación a nivel estado
* ¿Los efectos son consistentes?
```

### **P22: ¿Los resultados son consistentes con teoría económica?**

**Modelo teórico básico:** 
- Más crédito → Menos credit constraints
- Menos constraints → Más consumo + Menos trabajo (si leisure es normal good)

**Predicciones adicionales del modelo:**
1. Efecto mayor en credit-constrained
2. Efecto positivo en consumo (ya validado en Abdallah & Lastrapes 2012)
3. Efecto en fertility (validado en Lovenheim & Mumford 2013)

**Validar:** ¿Todas las predicciones se cumplen?

---

## 📚 CATEGORÍA 9: EXTENSIONES CON DATOS ADICIONALES

### **P23: ¿Qué pasó después de 2007?**

**Motivación:** Crisis financiera y Great Recession.

**Hipótesis:**
- H1: El efecto desapareció (home equity se esfumó)
- H2: El efecto persistió (deuda siguió alta)

**Datos:** Extender muestra hasta 2015+ usando LAUS data.

### **P24: ¿Hay efectos en entrepreneurship?**

**Motivación:** Acceso a crédito puede facilitar start un negocio.

**Datos:** Business Dynamics Statistics (BDS) del Census.

```stata
* Tasa de creación de negocios por estado-año
merge 1:1 statefips year using "bds_firm_creation.dta"

reg firm_entry_rate texas_post i.statefips i.year, ///
    robust cluster(statefips)
```

### **P25: ¿Efectos intergeneracionales?**

**Motivación:** Si padres trabajan menos, ¿afecta a educación de hijos?

**Datos:** 
- School enrollment rates
- Test scores (NAEP)
- College attendance

---

## 🎯 PROYECTOS FINALES SUGERIDOS

### **Proyecto 1: Mini-Paper de Robustez**
- Implementar P1-P3 (robustez temporal, anticipación, spillovers)
- Escribir 5-page note documentando hallazgos
- Discutir implicaciones para validez interna

### **Proyecto 2: Análisis de Mecanismos**
- Implementar P4-P6 (house prices, horas, equity)
- Estimar proporción del efecto por cada canal
- Crear diagram de mediation analysis

### **Proyecto 3: Heterogeneidad Profunda**
- Implementar P7-P9 (ciclo vida, deuda, urbano/rural)
- Identificar "winners" y "losers" del policy change
- Discutir equity considerations

### **Proyecto 4: Event Study Completo**
- Implementar P10-P11 (dinámica temporal)
- Crear gráficos de event study profesionales
- Comparar con otros natural experiments

### **Proyecto 5: Métodos Avanzados**
- Implementar P17-P20 (métodos alternativos)
- Comparar performance de 6+ métodos
- Recomendar "best practice" para futuros estudios

### **Proyecto 6: Policy Brief**
- Sintetizar hallazgos principales
- Analizar P14-P16 (welfare, policy implications)
- Escribir 2-page policy memo para policymakers

---

## 💡 TIPS PARA ELEGIR TU PREGUNTA

### **Considera:**
1. **Disponibilidad de datos:** ¿Tienes los datos necesarios?
2. **Complejidad técnica:** ¿Tienes las herramientas?
3. **Contribución:** ¿Agrega algo nuevo al paper original?
4. **Tiempo:** ¿Cuánto tiempo tienes?

### **Prioriza preguntas que:**
- ✅ Usen los datos ya disponibles en el replication package
- ✅ Se puedan responder en 1-2 semanas
- ✅ Tengan implicaciones claras (policy o theory)
- ✅ Sean publicables como "comment" o "note"

---

## 📝 TEMPLATE PARA TU ANÁLISIS

```markdown
# [Título de tu pregunta]

## Motivación
¿Por qué es importante esta pregunta?
¿Qué gap llena?

## Hipótesis
H0: [Null hypothesis]
H1: [Alternative hypothesis]

## Datos
- Dataset: [cuál usarás]
- Variables: [lista]
- Sample: [período, restricciones]

## Metodología
[Especificación econométrica]

## Resultados Esperados
[Qué esperas encontrar]

## Implicaciones
- Para el paper original
- Para la literatura
- Para policy
```

---

## 🎓 RECURSOS PARA IR MÁS PROFUNDO

### **Papers metodológicos:**
1. **Abadie et al. (2010):** Synthetic Control Methods
2. **Athey et al. (2021):** Matrix Completion
3. **Callaway & Sant'Anna (2021):** Difference-in-Differences
4. **Roth et al. (2023):** What's Trending in DID

### **Papers relacionados:**
1. **Abdallah & Lastrapes (2012):** Efectos en consumo
2. **Zevelev (2021):** Efectos en house prices
3. **Lovenheim & Mumford (2013):** Efectos en fertility
4. **Disney & Gathergood (2018):** House prices y labor supply (UK)

### **Tutoriales online:**
- Mixtape Sessions: Synthetic Control
- NBER Methods Lectures
- AEA Continuing Education

---

**¡Escoge una pregunta y comienza a explorar!** 🚀

Recuerda documentar todo tu proceso y código para que sea replicable.
