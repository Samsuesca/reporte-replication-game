#!/bin/bash

# Script para copiar archivos necesarios desde replicate/ a trabajo/

echo "=== Configurando espacio de trabajo para replicación ==="

# Directorio origen y destino
SOURCE="/Users/angelsamuelsuescarios/Documents/Maestria/ReplicationGames/replicate"
DEST="/Users/angelsamuelsuescarios/Documents/Maestria/ReplicationGames/trabajo"

# Copiar archivos de datos principales
echo "Copiando datos principales..."
cp "$SOURCE/data/state_year_panel_dataset.dta" "$DEST/data/"
cp "$SOURCE/data/basic_cps_IPUMS_lfp_by_group.dta" "$DEST/data/"
cp "$SOURCE/data/county_level_variables.dta" "$DEST/data/"
cp "$SOURCE/data/countypop_nber.dta" "$DEST/data/"
cp "$SOURCE/data/contiguous_countypairs_tx_border_states.dta" "$DEST/data/"
cp "$SOURCE/data/data_for_Matrix_Completion.csv" "$DEST/data/"
cp "$SOURCE/data/data_for_Matrix_Completion_energystate.csv" "$DEST/data/"
cp "$SOURCE/data/treat_matrix_for_Matrix_Completion.csv" "$DEST/data/"
cp "$SOURCE/data/treat_matrix_for_Matrix_Completion_energystate.csv" "$DEST/data/"

# Copiar resultados pre-computados de R
echo "Copiando resultados R pre-computados..."
cp "$SOURCE/data/R_mcpanel_results/mcpanel.dta" "$DEST/data/R_mcpanel_results/"
cp "$SOURCE/data/R_mcpanel_results/mcpanel_energystate.dta" "$DEST/data/R_mcpanel_results/"

# Copiar scripts de programas
echo "Copiando scripts de Stata..."
cp "$SOURCE/programs/"*.do "$DEST/programs/"
cp "$SOURCE/programs/"*.R "$DEST/programs/"
cp "$SOURCE/programs/"*.ado "$DEST/programs/"

# Copiar ado files
echo "Copiando archivos ado..."
cp "$SOURCE/programs/stata_ado_files/"*.ado "$DEST/programs/stata_ado_files/"
cp "$SOURCE/programs/stata_ado_files/"*.hlp "$DEST/programs/stata_ado_files/"
cp "$SOURCE/programs/stata_ado_files/"*.sthlp "$DEST/programs/stata_ado_files/"
cp "$SOURCE/programs/stata_ado_files/"*.pkg "$DEST/programs/stata_ado_files/"
cp "$SOURCE/programs/stata_ado_files/"*.def "$DEST/programs/stata_ado_files/"
cp "$SOURCE/programs/stata_ado_files/"*.plugin "$DEST/programs/stata_ado_files/" 2>/dev/null

# Copiar grec files
echo "Copiando archivos grec..."
cp "$SOURCE/programs/stata_ado_files/grec/"*.grec "$DEST/programs/stata_ado_files/grec/"

echo "=== ¡Configuración completada! ==="
echo ""
echo "Estructura creada en: $DEST"
echo ""
echo "Próximos pasos:"
echo "1. Editar programs/Master.do para actualizar la ruta del directorio"
echo "2. Ejecutar Master.do en Stata"
