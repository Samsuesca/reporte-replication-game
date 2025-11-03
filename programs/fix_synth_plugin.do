***********************************************
* FIX: Solución para error de synthopt.plugin
***********************************************

clear all

di ""
di "=== SOLUCIONANDO ERROR DE SYNTH PLUGIN ==="
di ""

* Opción 1: Instalar synth desde SSC
di "Instalando synth desde SSC..."
capture ssc install synth, replace

* Verificar instalación
di ""
di "Verificando instalación..."
which synth
which synth_ll

* Si funciona, verás la ruta de synth.ado
di ""
di "✓ synth instalado correctamente desde SSC"
di ""
di "AHORA PUEDES:"
di "1. Volver a correr Master.do"
di "2. O correr directamente:"
di "   do 'programs/Figure 2A, 2B, 4A, 4B, A2, A3, A4, A5, A6 Table 5.do'"
di ""
