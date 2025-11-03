***********************************************
* SCRIPT PARA RENOMBRAR ARCHIVOS PROBLEMÁTICOS
***********************************************

clear all
cd "/Users/angelsamuelsuescarios/Documents/Maestria/ReplicationGames/replicate"

di ""
di "=== DESHABILITANDO SYNTH LOCAL ==="
di ""

* Renombrar los archivos synth locales para que no se usen
local synth_files "synth synth_ll synth_no_rounding"

foreach file of local synth_files {
    capture confirm file "programs/stata_ado_files/`file'.ado"
    if _rc == 0 {
        di "Renombrando `file'.ado → `file'.ado.backup"
        !mv "programs/stata_ado_files/`file'.ado" "programs/stata_ado_files/`file'.ado.backup"
    }
}

* Renombrar el plugin también
capture confirm file "programs/stata_ado_files/synthopt.plugin"
if _rc == 0 {
    di "Renombrando synthopt.plugin → synthopt.plugin.backup"
    !mv "programs/stata_ado_files/synthopt.plugin" "programs/stata_ado_files/synthopt.plugin.backup"
}

di ""
di "✓ Archivos synth locales deshabilitados"
di ""
di "Ahora instala synth desde SSC:"
di "  ssc install synth, replace"
di ""
di "Luego ejecuta Master.do"
di ""
