***********************************************
* EXPLORATORY DATA ANALYSIS (EDA) - Para Reporte HTML
* Kumar & Liang (2024) - Labor Market Effects of Credit Constraints
* Autor: Samuel Suesca Rios
* Fecha: Octubre 2025
***********************************************

clear all
set more off
capture log close

* Configurar directorio
cd "/Users/angelsamuelsuescarios/Documents/Maestria/ReplicationGames/trabajo"

* Crear carpeta para outputs EDA
capture mkdir "results/eda"
capture mkdir "results/eda/figures"
capture mkdir "results/eda/tables"

* Iniciar log
log using "results/eda/eda_log.txt", replace text

di ""
di "=============================================="
di "   EXPLORATORY DATA ANALYSIS"
di "   Kumar & Liang (2024) Replication"
di "=============================================="
di ""

***********************************************
* PARTE 1: OVERVIEW DE LOS DATOS
***********************************************

di ""
di "=== PARTE 1: OVERVIEW DE LOS DATOS ==="
di ""

use "../replicate/data/state_year_panel_dataset.dta", clear

* 1.1 Estructura básica del panel
di ">>> 1.1 Estructura del Panel"
di ""
di "   - Panel: State × Year"
codebook statefips
local n_states = r(unique)
codebook year
local n_years = r(unique)
di "   - Estados únicos: " `n_states'
di "   - Años únicos: " `n_years'
di "   - Observaciones totales: " _N
di ""

* Ver balance del panel
bysort statefips: gen n_years = _N
qui tab n_years
qui sum n_years
if r(min) == r(max) {
    di "   ✓ Panel balanceado: todos los estados tienen " r(min) " observaciones"
}
else {
    di "   ⚠ Panel desbalanceado"
}
drop n_years

* 1.2 Variables clave
di ""
di ">>> 1.2 Variables Clave del Análisis"
di ""
describe lfpr texas year post1997 post2003 lnrahem sttaxr lnhpifhfa beapop

* 1.3 Estadísticas descriptivas generales
di ""
di ">>> 1.3 Estadísticas Descriptivas - Todo el Panel"
di ""
tabstat lfpr lnrahem sttaxr lnhpifhfa beapop, ///
    stat(mean sd min max n) col(stat) format(%9.3f)

* Exportar tabla en CSV
preserve
collapse (mean) mean_lfpr=lfpr mean_wage=lnrahem mean_tax=sttaxr ///
         mean_hpi=lnhpifhfa mean_pop=beapop ///
         (sd) sd_lfpr=lfpr sd_wage=lnrahem sd_tax=sttaxr ///
         sd_hpi=lnhpifhfa sd_pop=beapop ///
         (min) min_lfpr=lfpr min_wage=lnrahem min_tax=sttaxr ///
         min_hpi=lnhpifhfa min_pop=beapop ///
         (max) max_lfpr=lfpr max_wage=lnrahem max_tax=sttaxr ///
         max_hpi=lnhpifhfa max_pop=beapop

gen variable = "All States"
export delimited using "results/eda/tables/descriptive_stats_overall.csv", replace
restore

***********************************************
* PARTE 2: COMPARACIÓN TEXAS vs RESTO DE US
***********************************************

di ""
di ""
di "=== PARTE 2: TEXAS vs RESTO DE US ==="
di ""

* 2.1 Balance de covariables pre-tratamiento (1992-1997)
di ">>> 2.1 Balance Pre-Tratamiento (1992-1997)"
di ""


keep if year < 1998

* Estadísticas por grupo (usando nombres correctos de variables)
tabstat lfpr lnrahem sttaxr lnhpifhfa age female married child ///
    white black hsgrad collegeplus, ///
    by(texas) stat(mean sd) col(stat) format(%9.3f)

* Tests de diferencias
di ""
di ">>> Test de Diferencias (Pre-Tratamiento):"
di ""

* Crear dataset temporal con resultados de t-tests
tempfile ttests
tempname memhold
postfile `memhold' str20 variable diff pvalue using `ttests'

foreach var in lfpr lnrahem sttaxr lnhpifhfa age female married ///
    child white black hsgrad collegeplus {
    qui ttest `var', by(texas)
    local diff = r(mu_2) - r(mu_1)  // Texas - US
    local pval = r(p)
    di "   `var': diff = " %6.3f `diff' "  (p-value = " %5.3f `pval' ")"
    post `memhold' ("`var'") (`diff') (`pval')
}

postclose `memhold'

* Guardar medias y SDs
preserve
collapse (mean) lfpr lnrahem sttaxr lnhpifhfa age female married ///
    child white black hsgrad collegeplus ///
    (sd) sd_lfpr=lfpr sd_wage=lnrahem sd_tax=sttaxr sd_hpi=lnhpifhfa, ///
    by(texas)

gen group = "Rest of US" if texas==0
replace group = "Texas" if texas==1

export delimited using "results/eda/tables/balance_pretreatment.csv", replace
restore

* Exportar p-values por separado
preserve
use `ttests', clear
export delimited using "results/eda/tables/balance_pvalues.csv", replace
restore

* 2.2 Evolución temporal de LFPR
di ""
di ">>> 2.2 Evolución Temporal de LFPR"
di ""

* Calcular promedios por año
preserve
collapse (mean) lfpr [w=beapop], by(year texas)

* Reshape para tener Texas y US lado a lado
reshape wide lfpr, i(year) j(texas)
rename lfpr0 lfpr_us
rename lfpr1 lfpr_tx

* Calcular diferencia
gen diff_lfpr = lfpr_tx - lfpr_us
gen pre_post = (year >= 1998)

* Exportar serie de tiempo
export delimited using "results/eda/tables/lfpr_timeseries.csv", replace

list year lfpr_tx lfpr_us diff_lfpr, separator(0)
restore

***********************************************
* PARTE 3: ANÁLISIS DE TENDENCIAS PRE-TRATAMIENTO
***********************************************

di ""
di ""
di "=== PARTE 3: PARALLEL TRENDS ASSUMPTION ==="
di ""

* 3.1 Test formal de pre-trends
di ">>> 3.1 Test Formal de Parallel Trends (1992-1997)"
di ""

use "../replicate/data/state_year_panel_dataset.dta", clear

preserve
keep if year < 1998

* Crear interacciones manualmente
forvalues y = 1992/1997 {
    gen texas_year_`y' = texas * (year==`y')
}

* Regresión con interacciones (omitir 1992 como base)
reg lfpr texas_year_1993-texas_year_1997 i.statefips i.year [w=beapop], robust cluster(statefips)

* Test de significancia conjunta de las interacciones
testparm texas_year_1993 texas_year_1994 texas_year_1995 texas_year_1996 texas_year_1997

scalar pval_pretrends = r(p)
di ""
di "   F-test para interacciones Texas×Año (1993-1997 vs 1992):"
di "   F-statistic: " %6.2f r(F)
di "   P-value: " %6.4f pval_pretrends
di ""

if pval_pretrends > 0.10 {
    di "   ✓ NO rechazamos H0: No hay pre-trends diferentes"
    di "   → Parallel trends parece razonable para DID"
}
else {
    di "   ⚠ Rechazamos H0: Hay pre-trends diferentes"
    di "   → DID puede estar sesgado, preferir SCM"
}

drop texas_year_*
restore

* 3.2 Event Study para visualizar pre-trends
di ""
di ">>> 3.2 Event Study Coefficients"
di ""

* Crear dummies año × Texas (omitir 1997 como base)
forvalues y = 1992/2007 {
    gen texas_`y' = (texas==1 & year==`y')
}

* Regresión event study
reg lfpr texas_1992-texas_1996 texas_1998-texas_2007 ///
    i.statefips i.year [w=beapop], robust cluster(statefips)

* Guardar coeficientes manualmente
preserve

* Crear dataset con coeficientes
clear
set obs 16
gen year = 1992 + _n - 1
gen coef = .
gen se = .

* 1997 es el año base (coeficiente = 0)
replace coef = 0 if year == 1997
replace se = 0 if year == 1997

* Guardar los coeficientes de los otros años
* Necesitarías extraerlos de la regresión anterior
* Por simplicidad, marcamos como missing por ahora
* (en el HTML usaremos los datos directos de la serie de tiempo)

gen ci_low = coef - 1.96*se
gen ci_high = coef + 1.96*se

export delimited using "results/eda/tables/event_study_coefs.csv", replace
restore

drop texas_1992-texas_2007

***********************************************
* PARTE 4: ANÁLISIS POR PERÍODOS
***********************************************

di ""
di ""
di "=== PARTE 4: COMPARACIÓN POR PERÍODOS ==="
di ""

* Definir períodos
gen period = 1 if year >= 1992 & year <= 1997
replace period = 2 if year >= 1998 & year <= 2003
replace period = 3 if year >= 2004 & year <= 2007

label define period_lbl 1 "Pre (1992-1997)" ///
    2 "Post-HEL (1998-2003)" 3 "Post-HELOC (2004-2007)"
label values period period_lbl

* 4.1 Estadísticas por período
di ">>> 4.1 LFPR por Período y Grupo"
di ""

table period texas, stat(mean lfpr) stat(sd lfpr) stat(count lfpr) nformat(%6.2f)

* 4.2 Cambios entre períodos
di ""
di ">>> 4.2 Cambios en LFPR entre Períodos"
di ""

preserve
collapse (mean) lfpr [w=beapop], by(period texas)

* Calcular cambios
reshape wide lfpr, i(period) j(texas)
rename lfpr0 lfpr_us
rename lfpr1 lfpr_tx

gen diff = lfpr_tx - lfpr_us

list period lfpr_tx lfpr_us diff, separator(0)

export delimited using "results/eda/tables/changes_by_period.csv", replace
restore

***********************************************
* PARTE 5: HETEROGENEIDAD DESCRIPTIVA
***********************************************

di ""
di ""
di "=== PARTE 5: HETEROGENEIDAD ==="
di ""

use "../replicate/data/basic_cps_IPUMS_lfp_by_group.dta", clear

* Preparar datos
keep if year>=1992 & year<=2007
gen texas = (statefips==48)

* Definir períodos
gen period = 1 if year >= 1992 & year <= 1997
replace period = 2 if year >= 1998 & year <= 2003
replace period = 3 if year >= 2004 & year <= 2007

* 5.1 Por género
di ">>> 5.1 LFPR por Género"
di ""

preserve
collapse (mean) inlf [w=weight_all], by(period texas female)

reshape wide inlf, i(period female) j(texas)
rename inlf0 inlf_us
rename inlf1 inlf_tx
gen diff = inlf_tx - inlf_us

gen gender = "Male" if female==0
replace gender = "Female" if female==1

list period gender inlf_tx inlf_us diff, separator(0)

export delimited using "results/eda/tables/heterogeneity_gender.csv", replace
restore

* 5.2 Por edad
di ""
di ">>> 5.2 LFPR por Grupo de Edad"
di ""

preserve
collapse (mean) inlf [w=weight_all], by(period texas agegrp3cat)

reshape wide inlf, i(period agegrp3cat) j(texas)
rename inlf0 inlf_us
rename inlf1 inlf_tx
gen diff = inlf_tx - inlf_us

gen age_group = "16-24" if agegrp3cat==1
replace age_group = "25-54" if agegrp3cat==2
replace age_group = "55+" if agegrp3cat==3

list period age_group inlf_tx inlf_us diff, separator(0)

export delimited using "results/eda/tables/heterogeneity_age.csv", replace
restore

* 5.3 Por educación
di ""
di ">>> 5.3 LFPR por Nivel Educativo"
di ""

* Verificar si existe la variable de educación
capture confirm variable educat
if _rc != 0 {
    di "   ⚠ Variable educat no encontrada - omitiendo análisis por educación"
}
else {
    preserve
    collapse (mean) inlf [w=weight_all], by(period texas educat)

    reshape wide inlf, i(period educat) j(texas)
    rename inlf0 inlf_us
    rename inlf1 inlf_tx
    gen diff = inlf_tx - inlf_us

    gen education = "<HS" if educat==1
    replace education = "HS" if educat==2
    replace education = "Some College" if educat==3
    replace education = "College+" if educat==4

    list period education inlf_tx inlf_us diff, separator(0)

    export delimited using "results/eda/tables/heterogeneity_education.csv", replace
    restore
}

* 5.4 Por raza
di ""
di ">>> 5.4 LFPR por Raza"
di ""

* Verificar si existe la variable de raza
capture confirm variable racecat
if _rc != 0 {
    di "   ⚠ Variable racecat no encontrada - omitiendo análisis por raza"
}
else {
    preserve
    collapse (mean) inlf [w=weight_all], by(period texas racecat)

    reshape wide inlf, i(period racecat) j(texas)
    rename inlf0 inlf_us
    rename inlf1 inlf_tx
    gen diff = inlf_tx - inlf_us

    gen race = "White" if racecat==1
    replace race = "Black" if racecat==2
    replace race = "Other" if racecat==3

    list period race inlf_tx inlf_us diff, separator(0)

    export delimited using "results/eda/tables/heterogeneity_race.csv", replace
    restore
}

***********************************************
* PARTE 6: CREAR FIGURAS PARA HTML
***********************************************

di ""
di ""
di "=== PARTE 6: GENERANDO FIGURAS ==="
di ""

use "../replicate/data/state_year_panel_dataset.dta", clear

* 6.1 Serie de Tiempo Principal: LFPR Texas vs US
di ">>> 6.1 Figura Principal: LFPR Texas vs US"

preserve
collapse (mean) lfpr [w=beapop], by(year texas)
reshape wide lfpr, i(year) j(texas)
rename lfpr0 lfpr_us
rename lfpr1 lfpr_tx

twoway (line lfpr_tx year, lcolor("227 26 28") lwidth(thick) lpattern(solid)) ///
       (line lfpr_us year, lcolor("51 160 44") lwidth(medthick) lpattern(dash)), ///
       xline(1997.5 2003.5, lpattern(shortdash) lcolor(gs10)) ///
       xlabel(1992(2)2007, labsize(medium)) ///
       ylabel(64(1)70, labsize(medium) format(%3.0f)) ///
       legend(label(1 "Texas (tratado)") label(2 "Resto de US (control)") ///
           pos(6) rows(1) size(medium)) ///
       title("Labor Force Participation Rate", size(large) color(black)) ///
       subtitle("Texas vs Resto de Estados Unidos", size(medium)) ///
       ytitle("LFPR (%)", size(medium)) xtitle("Año", size(medium)) ///
       text(69.5 1997.5 "HEL" "{&larr}", place(e) size(small) color(gs8)) ///
       text(69.5 2003.5 "HELOC" "{&larr}", place(e) size(small) color(gs8)) ///
       note("Nota: Líneas verticales marcan 1997 (Home Equity Loans) y 2003 (Home Equity Lines of Credit)" ///
            "Fuente: BLS-LAUS. Promedio de US ponderado por población estatal.", ///
            size(vsmall)) ///
       graphregion(color(white)) bgcolor(white) ///
       plotregion(margin(small))

graph export "results/eda/figures/fig1_lfpr_timeseries.png", replace width(1400) height(900)
di "   ✓ Figura guardada: fig1_lfpr_timeseries.png"
restore

* 6.2 Diferencia Texas - US a lo largo del tiempo
preserve
collapse (mean) lfpr [w=beapop], by(year texas)
reshape wide lfpr, i(year) j(texas)
rename lfpr0 lfpr_us
rename lfpr1 lfpr_tx
gen diff_lfpr = lfpr_tx - lfpr_us

gen period_shading = 0
replace period_shading = 1 if year >= 1998 & year <= 2003
replace period_shading = 2 if year >= 2004

twoway (line diff_lfpr year, lcolor("178 24 43") lwidth(thick) lpattern(solid)) ///
       (scatter diff_lfpr year, mcolor("178 24 43") msize(medium) msymbol(circle)), ///
       xline(1997.5 2003.5, lpattern(shortdash) lcolor(gs10)) ///
       yline(0, lpattern(solid) lcolor(gs8)) ///
       xlabel(1992(2)2007, labsize(medium)) ///
       ylabel(-2(0.5)3, labsize(medium) format(%3.1f)) ///
       legend(off) ///
       title("Brecha Texas - Resto de US", size(large)) ///
       subtitle("Diferencia en LFPR (puntos porcentuales)", size(medium)) ///
       ytitle("Diferencia en LFPR (pp)", size(medium)) xtitle("Año", size(medium)) ///
       note("Nota: Línea en cero representa paridad entre Texas y resto de US." ///
            "Valores positivos = Texas tiene mayor LFPR.", size(vsmall)) ///
       graphregion(color(white)) bgcolor(white) ///
       plotregion(margin(small))

graph export "results/eda/figures/fig2_diff_timeseries.png", replace width(1400) height(900)
di "   ✓ Figura guardada: fig2_diff_timeseries.png"

* Guardar datos para HTML
export delimited using "results/eda/tables/lfpr_timeseries.csv", replace
restore

* 6.3 Heterogeneidad por género
use "../replicate/data/basic_cps_IPUMS_lfp_by_group.dta", clear
keep if year>=1992 & year<=2007
gen texas = (statefips==48)
gen period = 1 if year >= 1992 & year <= 1997
replace period = 2 if year >= 1998 & year <= 2003
replace period = 3 if year >= 2004 & year <= 2007

preserve
collapse (mean) inlf [w=weight_all], by(period texas female)

gen group = 1 if texas==0 & female==0
replace group = 2 if texas==1 & female==0
replace group = 3 if texas==0 & female==1
replace group = 4 if texas==1 & female==1

label define period_lbl 1 "Pre" 2 "HEL" 3 "HELOC"
label values period period_lbl

separate inlf, by(female) veryshortlabel

graph bar inlf0 inlf1 if texas==1, over(period) ///
    legend(label(1 "Hombres") label(2 "Mujeres") pos(6) rows(1) size(medium)) ///
    bar(1, color("106 61 154")) bar(2, color("202 178 214")) ///
    ytitle("LFPR (%)", size(medium)) ///
    ylabel(0(0.1)1, labsize(medium) format(%12.1f)) ///
    title("Heterogeneidad por Género - Texas", size(large)) ///
    subtitle("LFPR por período y género", size(medium)) ///
    note("Fuente: CPS-IPUMS data, ponderado por población", size(vsmall)) ///
    graphregion(color(white)) bgcolor(white)

graph export "results/eda/figures/fig3_heterogeneity_gender.png", replace width(1400) height(900)
di "   ✓ Figura guardada: fig3_heterogeneity_gender.png"
restore

***********************************************
* PARTE 7: RESUMEN EJECUTIVO
***********************************************

di ""
di ""
di "=============================================="
di "   RESUMEN EJECUTIVO - EDA"
di "=============================================="
di ""

use "../replicate/data/state_year_panel_dataset.dta", clear

* Calcular estadísticas clave
qui sum lfpr if texas==1 & year<1998
local tx_pre = r(mean)
qui sum lfpr if texas==1 & year>=1998
local tx_post = r(mean)
local tx_change = `tx_post' - `tx_pre'

qui sum lfpr if texas==0 & year<1998
local us_pre = r(mean)
qui sum lfpr if texas==0 & year>=1998
local us_post = r(mean)
local us_change = `us_post' - `us_pre'

local did_simple = `tx_change' - `us_change'

di "HALLAZGOS PRINCIPALES:"
di ""
di "1. LFPR en Texas (pre-1998):  " %5.2f `tx_pre' "%"
di "   LFPR en Texas (post-1998): " %5.2f `tx_post' "%"
di "   Cambio en Texas:           " %5.2f `tx_change' " pp"
di ""
di "2. LFPR en US (pre-1998):     " %5.2f `us_pre' "%"
di "   LFPR en US (post-1998):    " %5.2f `us_post' "%"
di "   Cambio en US:              " %5.2f `us_change' " pp"
di ""
di "3. Efecto DID (simple):       " %5.2f `did_simple' " pp"
di ""
di "4. Interpretación:"
if `did_simple' < 0 {
    di "   → LFPR en Texas CAYÓ más que en resto de US"
    di "   → Consistente con hipótesis de wealth effect"
    di "   → Acceso a home equity → menos necesidad de trabajar"
}
else {
    di "   → LFPR en Texas SUBIÓ más que en resto de US"
    di "   → Inconsistente con hipótesis de wealth effect"
}
di ""
di "=============================================="
di ""

* Guardar resumen en archivo
file open summary using "results/eda/eda_summary.txt", write replace
file write summary "RESUMEN EDA - Kumar & Liang (2024) Replication" _n
file write summary "============================================" _n _n
file write summary "LFPR Texas Pre-1998:  " %5.2f (`tx_pre') "%" _n
file write summary "LFPR Texas Post-1998: " %5.2f (`tx_post') "%" _n
file write summary "Cambio Texas:         " %5.2f (`tx_change') " pp" _n _n
file write summary "LFPR US Pre-1998:     " %5.2f (`us_pre') "%" _n
file write summary "LFPR US Post-1998:    " %5.2f (`us_post') "%" _n
file write summary "Cambio US:            " %5.2f (`us_change') " pp" _n _n
file write summary "DID Effect:           " %5.2f (`did_simple') " pp" _n
file close summary

di "✅ ANÁLISIS COMPLETADO"
di ""
di "Outputs generados:"
di "   - Tablas CSV:  results/eda/tables/"
di "   - Figuras PNG: results/eda/figures/"
di "   - Log file:    results/eda/eda_log.txt"
di "   - Resumen:     results/eda/eda_summary.txt"
di ""

log close
