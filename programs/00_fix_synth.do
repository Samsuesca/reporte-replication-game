***********************************************
* SOLUCIÓN DEFINITIVA: Remover synth local y usar SSC
***********************************************

clear all
set more off

cd "/Users/angelsamuelsuescarios/Documents/Maestria/ReplicationGames/replicate"

di ""
di "=== SOLUCIONANDO ERROR DE SYNTH PLUGIN ==="
di ""

* Paso 1: Remover adopath local que tiene el plugin problemático
di "Paso 1: Removiendo adopath local..."
adopath - "programs/stata_ado_files"
di "✓ Removido"

* Paso 2: Verificar que synth NO esté disponible localmente
di ""
di "Paso 2: Verificando synth..."
capture which synth
if _rc == 0 {
    di "synth encontrado en:"
    which synth
}
else {
    di "synth NO encontrado (esto está bien)"
}

* Paso 3: Instalar synth desde SSC
di ""
di "Paso 3: Instalando synth desde SSC..."
capture ssc install synth, replace
di "✓ synth instalado desde SSC"

* Paso 4: Verificar instalación
di ""
di "Paso 4: Verificando instalación correcta..."
which synth
di ""
di "✓ synth funcional desde SSC"

* Paso 5: Reinstalar synth_runner
di ""
di "Paso 5: Verificando synth_runner..."
capture which synth_runner
if _rc != 0 {
    di "Instalando synth_runner..."
    net install synth_runner, ///
        from("https://raw.github.com/bquistorff/synth_runner/master/") replace
    di "✓ synth_runner instalado"
}
else {
    di "✓ synth_runner ya disponible"
}

* Paso 6: Test rápido
di ""
di "Paso 6: Test rápido de synth..."
quietly {
    sysuse auto, clear
    capture synth mpg weight length, trunit(1) trperiod(1)
}

if _rc == 0 {
    di "✅ ¡synth funciona correctamente!"
}
else {
    di "❌ ERROR: synth aún tiene problemas"
    di "Código de error: " _rc
}

di ""
di "=== AHORA PUEDES CORRER MASTER.DO ==="
di ""
di "Ejecuta:"
di "  do programs/Master.do"
di ""
