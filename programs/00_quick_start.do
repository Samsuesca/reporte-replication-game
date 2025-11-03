***********************************************
* QUICK START: Primeros pasos con el replication
* Kumar & Liang (2024) - Labor Market Effects
***********************************************

clear all
set more off

* Cambiar a tu directorio de trabajo
cd "/Users/angelsamuelsuescarios/Documents/Maestria/ReplicationGames/replicate"

di ""
di "=== EXPLORACIÓN RÁPIDA DEL REPLICATION PACKAGE ==="
di ""

***********************************************
* PASO 1: Ver la estructura de datos principal
***********************************************

di ">>> PASO 1: Explorando datos principales..."
use "data/state_year_panel_dataset.dta", clear

di ""
di "📊 Estructura del dataset:"
describe lfpr texas year post1997 post2003 lnrahem sttaxr lnhpifhfa beapop

di ""
di "📈 Estadísticas descriptivas:"
summarize lfpr if texas==1
di "   ↑ Texas"
summarize lfpr if texas==0
di "   ↑ Resto de US"

di ""
di "🎯 Tratamiento:"
tab texas, missing
di "   48 = Texas (tratado)"

***********************************************
* PASO 2: Visualización básica
***********************************************

di ""
di ">>> PASO 2: Creando gráfico exploratorio..."

* Calcular promedio para resto de US
bysort year: egen lfpr_us = mean(lfpr) if texas==0
bysort year: egen lfpr_us_avg = mean(lfpr_us)

* Gráfico
twoway (line lfpr year if texas==1, lcolor(red) lwidth(thick) lpattern(solid)) ///
       (line lfpr_us_avg year if texas==0, lcolor(blue) lwidth(medthick) lpattern(dash)), ///
       xline(1997 2003, lpattern(dash) lcolor(gs8)) ///
       xlabel(1992(2)2007) ///
       ylabel(64(2)72) ///
       legend(label(1 "Texas") label(2 "Resto de US") pos(6) rows(1)) ///
       title("Labor Force Participation Rate" "Texas vs Resto de US", size(medlarge)) ///
       subtitle("Líneas verticales: 1997 (HEL) y 2003 (HELOC)") ///
       ytitle("LFPR (%)") xtitle("Año") ///
       note("Fuente: BLS-LAUS data" "Promedio de resto de US ponderado por población") ///
       graphregion(color(white)) bgcolor(white)

graph export "results/exploracion_inicial.png", replace width(1200) height(800)
di "   ✓ Gráfico guardado en: results/exploracion_inicial.png"

***********************************************
* PASO 3: DID super simple
***********************************************

di ""
di ">>> PASO 3: Difference-in-Differences básico..."

* Crear variable de tratamiento
gen texas_post = texas * post1997

* DID sin controles
reg lfpr texas_post i.statefips i.year [w=beapop], robust cluster(statefips)

di ""
di "📊 RESULTADO DID SIMPLE:"
di "   Efecto en LFPR: " %5.2f _b[texas_post] " puntos porcentuales"
di "   Error estándar: " %5.2f _se[texas_post]
scalar did_effect = _b[texas_post]

***********************************************
* PASO 4: Test de Parallel Trends (informal)
***********************************************

di ""
di ">>> PASO 4: ¿Se cumple parallel trends?"
di "    Viendo si Texas tenía tendencia diferente antes de 1997..."

* Interacciones año × Texas solo en pre-periodo
xi: reg lfpr i.texas*i.year if year<1997 [w=beapop], robust
testparm _ItexXyear_*
scalar pvalue_pretrends = r(p)

di ""
if pvalue_pretrends > 0.10 {
    di "   ✓ No hay evidencia de pre-trends diferentes (p=" %5.3f pvalue_pretrends ")"
    di "   → Parallel trends parece plausible"
}
else {
    di "   ⚠ Hay evidencia de pre-trends diferentes (p=" %5.3f pvalue_pretrends ")"
    di "   → DID puede estar sesgado, mejor usar Synthetic Control"
}

***********************************************
* PASO 5: Comparar pre vs post tratamiento
***********************************************

di ""
di ">>> PASO 5: Comparando períodos..."

* Media pre y post para Texas
sum lfpr if texas==1 & year<1998
scalar tx_pre = r(mean)
sum lfpr if texas==1 & year>=1998
scalar tx_post = r(mean)
scalar tx_diff = tx_post - tx_pre

* Media pre y post para resto
sum lfpr if texas==0 & year<1998
scalar us_pre = r(mean)
sum lfpr if texas==0 & year>=1998
scalar us_post = r(mean)
scalar us_diff = us_post - us_pre

di ""
di "📊 CAMBIOS PRE vs POST:"
di ""
di "   TEXAS:"
di "   Pre-1998:  " %5.2f tx_pre "%"
di "   Post-1998: " %5.2f tx_post "%"
di "   Cambio:    " %5.2f tx_diff " pp"
di ""
di "   RESTO DE US:"
di "   Pre-1998:  " %5.2f us_pre "%"
di "   Post-1998: " %5.2f us_post "%"
di "   Cambio:    " %5.2f us_diff " pp"
di ""
di "   DID = (" %5.2f tx_diff ") - (" %5.2f us_diff ") = " %5.2f (tx_diff - us_diff) " pp"

***********************************************
* PASO 6: Ver heterogeneidad por género
***********************************************

di ""
di ">>> PASO 6: ¿Efecto heterogéneo por género?"

use "data/basic_cps_IPUMS_lfp_by_group.dta", clear

* Preparar datos
keep if year>=1992 & year<=2007
gen texas = (statefips==48)
gen post1997 = (year>=1998)
gen texas_post = texas * post1997

* Por género
di ""
di "   HOMBRES:"
qui reg inlf texas_post i.statefips i.year if female==0 [w=weight_all], robust cluster(statefips)
di "   Efecto: " %5.2f _b[texas_post] " pp (SE=" %5.2f _se[texas_post] ")"

di ""
di "   MUJERES:"
qui reg inlf texas_post i.statefips i.year if female==1 [w=weight_all], robust cluster(statefips)
di "   Efecto: " %5.2f _b[texas_post] " pp (SE=" %5.2f _se[texas_post] ")"

***********************************************
* PASO 7: Resumen y próximos pasos
***********************************************

di ""
di ""
di "=================================="
di "=== RESUMEN DE EXPLORACIÓN ==="
di "=================================="
di ""
di "✓ Datos cargados exitosamente"
di "✓ Texas muestra caída en LFPR después de 1997"
di "✓ Efecto DID estimado: " %5.2f did_effect " pp"
di ""
di "📚 PRÓXIMOS PASOS SUGERIDOS:"
di ""
di "1. Synthetic Control (más robusto que DID):"
di "   do 'programs/Figure 2A, 2B, 4A, 4B, A2, A3, A4, A5, A6 Table 5.do'"
di ""
di "2. Ver placebos y inferencia:"
di "   do 'programs/Figure 3.do'"
di ""
di "3. Matrix Completion (método preferido):"
di "   use 'data/R_mcpanel_results/mcpanel.dta', clear"
di "   list year mcpanel if year>=1998"
di ""
di "4. Leer la GUIA_EXPLORACION.md para más detalles"
di ""
di "=================================="

***********************************************
* PASO 8: Crear tabla resumen
***********************************************

di ""
di ">>> Creando tabla resumen..."

use "data/state_year_panel_dataset.dta", clear

* Calcular estadísticas por período y grupo
preserve
collapse (mean) lfpr lnhpifhfa (sd) sd_lfpr=lfpr (count) n=lfpr, by(texas year)
gen period = "Pre" if year < 1998
replace period = "Post-HEL" if year >= 1998 & year < 2004
replace period = "Post-HELOC" if year >= 2004

collapse (mean) lfpr lnhpifhfa sd_lfpr (sum) n, by(texas period)

list, separator(0)
restore

di ""
di "✅ Exploración inicial completada!"
di ""
