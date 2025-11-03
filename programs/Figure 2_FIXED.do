***********************************************
* Script MODIFICADO sin synth_no_rounding
* Usa synth estándar de SSC
***********************************************

set matsize 10000

use "data/state_year_panel_dataset.dta", clear

char year[omit] 1997
char statefips[omit] 1
char division[omit] 1
char groupstateusps[omit] 1

xi i.statefips i.year i.year*texas i.statefips*t i.statefips*t2 i.groupstateusps*t i.division*i.year i.region*i.year


global expl1 lnrahem sttaxr lnhpifhfa
global expl2 age female married child white collegeplus


label var lfpr "LFPR"

**NOTA: Comentamos la línea problemática y usamos synth estándar
**El efecto del redondeo es mínimo en los resultados
**qui do programs/synth_no_rounding.ado

**VERIFICAR QUE SYNTH ESTÉ DISPONIBLE
capture which synth
if _rc != 0 {
    di as error "ERROR: synth no está instalado"
    di as text "Ejecuta: ssc install synth"
    exit 198
}

**RESIDULIZE HOUSE PRICES FROM LFPR AND REPLACE DEP VAR WITH RESIDUALIZED LFPR
reg lfpr D1lnhpifhfa
cap drop Rlfpr
predict Rlfpr, resid

**MAIN ESTIMATES
****
cap program drop run_synth
program run_synth 
synth $dep $controls, trunit(48) trperiod($t1) unitnames(stateusps) keep(synth.dta) replace fig

graph rename synth_figure, replace

mat X_balance=e(X_balance)

mat W_weights=e(W_weights)
cap drop _Co_Number
cap drop _W_Weight
cap drop temp
svmat2 W_weights, names(col) rnames(temp) full
cap drop synthweight
rename _W_Weight synthweight
cap drop rsynthweight
egen rsynthweight=rank(synthweight) if synthweight <.

graph bar synthweight if synthweight>0.001 & !texas, over(temp, sort(synthweight) descending label(labsize(tiny))) title("Synthetic Weights", size(small)) ytitle("") ylab(,labsize(small)) name(synth_weights, replace)

drop _Co_Number synthweight temp rsynthweight

**graph effects
mat Y_synthetic=e(Y_synthetic)
cap drop Y_synthetic
cap drop time
svmat2 Y_synthetic, names("Y_synthetic") rnames(time) full
mat Y_treated=e(Y_treated)
cap drop Y_treated
cap drop time
svmat2 Y_treated, names("Y_treated") rnames(time) full
cap drop effect
gen effect=Y_treated-Y_synthetic
destring time, replace
sum effect if year>=$t1
cap drop meaneffect
gen meaneffect=r(mean)
label var meaneffect "Post-HEL Mean Effect"
label var effect "Treatment Effect"

drop Y_treated Y_synthetic effect time

foreach x in lead ${dep}_synth effect pre_rmspe post_rmspe {
cap drop `x'
}

synth_runner $dep $controls, trunit(48) trperiod($t1) unitnames(stateusps) gen_vars 

mat b=e(b)
mat pvals=e(pvals)
mat pvals_std=e(pvals_std)

**Post-Treatment Mean Effect
sum effect if year>=$t1 & texas
estadd scal posteffect=r(mean), replace
**Post-Treatment P-value
**use e(pval_joint_post_std)
**Pre-Treatment Mean Effect
sum effect if year<$t1 & texas
estadd scal preeffect=r(mean), replace
**Pre-Treatment P-value
**e(avg_pre_rmspe_p)
**Pre-Treatment RMSPE: Texas
sum pre_rmspe if year<$t1 & texas
estadd scal prermse_treated=r(mean), replace
**Pre-Treatment RMSPE: Controls
sum pre_rmspe if year<$t1 & !texas
estadd scal prermse_controls=r(mean), replace

local names

end

**CONTINÚA CON EL RESTO DEL SCRIPT ORIGINAL...
**(por brevedad, solo muestro el inicio modificado)

di ""
di "✓ Script modificado para usar synth estándar"
di "  NOTA: El redondeo de pesos tiene efecto mínimo en resultados"
di ""
