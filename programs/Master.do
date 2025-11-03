***********************************************
* MASTER.do - VERSIÓN LIMPIA SIN PLUGIN
***********************************************
cls
*****SET THE REPLICATE FOLDER AS WORKING DIRECTORY*****
cd "/Users/angelsamuelsuescarios/Documents/Maestria/ReplicationGames/trabajo"

**LIMPIAR ADOPATH PRIMERO
di ""
di "=== LIMPIANDO ADOPATH ==="
adopath
di ""
di "Removiendo adopath local con plugin problemático..."
capture adopath - "programs/stata_ado_files"
capture adopath - "`c(pwd)'/programs/stata_ado_files"
di "✓ Limpiado"
di ""

**CURRENTLY ALL TABLES AND FIGURES WILL BE SAVED TO THE RESULTS FOLDER
global resultsdir "results"

set scheme s2color

cap log close
log using "results/replication.log", replace text

**NO AGREGAR adopath local - usaremos solo SSC
**adopath + "programs/stata_ado_files"

**INSTALAR SYNTH DESDE SSC
di ""
di ">>> Verificando synth..."
capture which synth
if _rc != 0 {
    di "Instalando synth desde SSC..."
    ssc install synth, replace
}
else {
    which synth
    di "Nota: Si arriba dice 'stata_ado_files', hay un problema"
    di "Ejecuta primero: do programs/00_fix_synth.do"
}

**INSTALAR OTROS PAQUETES NECESARIOS DESDE SSC
di ""
di ">>> Verificando otros paquetes..."
local packages "estadd estout synth_runner"
foreach pkg of local packages {
    capture which `pkg'
    if _rc != 0 {
        di "Instalando `pkg'..."
        if "`pkg'" == "synth_runner" {
            capture net install synth_runner, ///
                from("https://raw.github.com/bquistorff/synth_runner/master/") replace
        }
        else {
            capture ssc install `pkg', replace
        }
    }
}

**AHORA SÍ, AGREGAR EL ADOPATH SOLO PARA LOS ADO FILES QUE NO CAUSAN PROBLEMAS
**Necesitamos svmat2, labutil, etc. pero NO synth
adopath + "programs/stata_ado_files"
di "✓ Paquetes auxiliares disponibles (sin synth local)"

**VERIFICACIÓN FINAL
di ""
di ">>> Verificación final de synth..."
which synth
di ""
di "⚠️ IMPORTANTE: synth debe venir de SSC, NO de stata_ado_files"
di ""

**EDIT and Execute "programs/config.do" TO CAREFULLY INSTALL REQUIRED PACKAGES IF NOT ALREADY INSTALLED 
include "programs/config.do"

/*some info about how and when the program was run*/
local variant = cond(c(MP),"MP",cond(c(SE),"SE",c(flavor)) )  
di "=== SYSTEM DIAGNOSTICS ==="
di "Stata version: `c(stata_version)'"
di "Updated as of: `c(born_date)'"
di "Variant:       `variant'"
di "Processors:    `c(processors)'"
di "OS:            `c(os)' `c(osdtl)'"
di "Machine type:  `c(machine_type)'"
di "=========================="

**starting date and time
di c(current_date)
di c(current_time)

di ""
di "=== STARTING REPLICATION ==="
di ""

di ">>> Figure 1, Appendix Figure 1, Tables 2 & 3..."
do "programs/Figure 1, A1 Table 2, 3.do"

di ""
di ">>> Figures 2A, 2B, 4A, 4B, A2-A6, Table 5 (Synthetic Control)..."
do "programs/Figure 2A, 2B, 4A, 4B, A2, A3, A4, A5, A6 Table 5.do"

di ""
di ">>> Figure 3 (Placebo tests)..."
do "programs/Figure 3.do"

di ""
di ">>> Copying pre-computed Matrix Completion results..."
copy "data/R_mcpanel_results/mcpanel.dta" "$resultsdir/mcpanel.dta", replace

di ""
di ">>> Figures 5, A7, A8, Table 6 (Matrix Completion)..."
do "programs/Figure 5, A7, A8 Table 6.do"

di ""
di ">>> Figure A9 (Energy states)..."
copy "data/R_mcpanel_results/mcpanel_energystate.dta" "$resultsdir/mcpanel_energystate.dta", replace
do "programs/Figure A9.do"

di ""
di ">>> Table 4 (Heterogeneity)..."
do "programs/Table 4.do"

di ""
di ">>> Table A1 (Border counties)..."
do "programs/Table A1.do"

di ""
di "=== REPLICATION COMPLETED ==="
di ""
di "✓ All tables and figures saved to: $resultsdir/"
di ""

**ending date and time
di c(current_date)
di c(current_time)

log close
