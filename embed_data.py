#!/usr/bin/env python3
"""
Script para embebed datos CSV en JavaScript
Genera embedded_data.js con todos los datos necesarios para el reporte HTML
"""

import csv
import json
import os
from pathlib import Path

def csv_to_js_array(csv_file, var_name):
    """Convierte CSV a array de objetos JavaScript"""
    if not os.path.exists(csv_file):
        print(f"⚠️  Archivo no encontrado: {csv_file}")
        return None

    with open(csv_file, 'r', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        data = []
        for row in reader:
            # Convertir números de string a float cuando sea posible
            processed_row = {}
            for key, value in row.items():
                try:
                    # Intentar convertir a número
                    processed_row[key] = float(value) if '.' in value else int(value)
                except (ValueError, AttributeError):
                    # Mantener como string si no es número
                    processed_row[key] = value
            data.append(processed_row)

    js_code = f"const {var_name} = {json.dumps(data, indent=2)};"
    print(f"✅ Convertido: {csv_file} → {var_name} ({len(data)} filas)")
    return js_code

# Definir todos los archivos CSV a convertir
base_path = 'results/eda'

files_to_convert = {
    # Tablas principales
    f'{base_path}/tables/balance_pretreatment.csv': 'balanceData',
    f'{base_path}/tables/balance_pvalues.csv': 'pvaluesData',
    f'{base_path}/tables/heterogeneity_gender.csv': 'heteroGender',
    f'{base_path}/tables/heterogeneity_age.csv': 'heteroAge',
    f'{base_path}/tables/event_study_coefs.csv': 'eventStudy',
    f'{base_path}/tables/descriptive_stats_overall.csv': 'descriptiveStats',
    f'{base_path}/tables/changes_by_period.csv': 'changesByPeriod',
    f'{base_path}/tables/lfpr_timeseries.csv': 'lfprTimeseries',

    # Calidad de datos
    f'{base_path}/data_quality/missings_main.csv': 'missingsData',
    f'{base_path}/data_quality/distributions_main.csv': 'distributionsData',
    f'{base_path}/data_quality/density_lfpr.csv': 'densityData',
    f'{base_path}/data_quality/stats_by_period.csv': 'statsData',
    f'{base_path}/data_quality/summary_cps.csv': 'summaryCPS',
}

print("=" * 60)
print("🚀 Generando datos embebidos para HTML autónomo")
print("=" * 60)
print()

# Generar código JavaScript
js_output = """// ========================================
// DATOS EMBEBIDOS - Generado automáticamente
// Script: embed_data.py
// No editar manualmente
// ========================================

"""

for csv_file, var_name in files_to_convert.items():
    js_code = csv_to_js_array(csv_file, var_name)
    if js_code:
        js_output += js_code + "\n\n"

# Guardar archivo JavaScript
output_file = f'{base_path}/embedded_data.js'
with open(output_file, 'w', encoding='utf-8') as f:
    f.write(js_output)

print()
print("=" * 60)
print(f"✅ Archivo generado: {output_file}")
print(f"📦 Tamaño: {os.path.getsize(output_file) / 1024:.1f} KB")
print("=" * 60)
print()
print("📋 Próximos pasos:")
print("1. Modificar reporte_completo.html para usar datos embebidos")
print("2. Probar HTML localmente")
print("3. Subir a Netlify o GitHub Pages")
