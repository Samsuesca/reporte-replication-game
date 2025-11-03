***********************************************
* SOLUCIÓN: Instalar addplot y otros paquetes faltantes
***********************************************

clear all
cd "/Users/angelsamuelsuescarios/Documents/Maestria/ReplicationGames/replicate"

di ""
di "=== INSTALANDO PAQUETES FALTANTES ==="
di ""

* addplot es parte del paquete gr0002_3
di ">>> Instalando addplot..."
capture which addplot
if _rc != 0 {
    di "Instalando gr0002_3 (incluye addplot)..."
    net install gr0002_3, from("http://www.stata.com/stb/stb56") replace
    di "✓ addplot instalado"
}
else {
    di "✓ addplot ya disponible"
}

* Verificar otros comandos gráficos comunes
di ""
di ">>> Verificando otros paquetes gráficos..."

local graph_packages "grc1leg coefplot"
foreach pkg of local graph_packages {
    capture which `pkg'
    if _rc != 0 {
        di "Instalando `pkg'..."
        capture ssc install `pkg', replace
    }
}

* Lista completa de paquetes para este replication
di ""
di ">>> Instalando/verificando TODOS los paquetes necesarios..."

local all_packages "synth estadd estout eststo esttab grc1leg coefplot"
foreach pkg of local all_packages {
    capture which `pkg'
    if _rc != 0 {
        di "Instalando `pkg'..."
        capture ssc install `pkg', replace
        if _rc == 0 {
            di "  ✓ `pkg' instalado"
        }
        else {
            di "  ⚠ No se pudo instalar `pkg' desde SSC"
        }
    }
    else {
        di "✓ `pkg' ya disponible"
    }
}

* synth_runner requiere instalación especial
capture which synth_runner
if _rc != 0 {
    di ""
    di ">>> Instalando synth_runner desde GitHub..."
    capture net install synth_runner, ///
        from("https://raw.github.com/bquistorff/synth_runner/master/") replace
    if _rc == 0 {
        di "✓ synth_runner instalado"
    }
}
else {
    di "✓ synth_runner ya disponible"
}

di ""
di "=== INSTALACIÓN COMPLETADA ==="
di ""
di "Ahora puedes ejecutar Master.do"
di ""
