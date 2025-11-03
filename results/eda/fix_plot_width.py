import re

with open('reporte_web.html', 'r', encoding='utf-8') as f:
    html = f.read()

# Agregar autosize: true a todos los layouts que no lo tengan
html = re.sub(
    r'(const layout\d* = \{[^}]*height: \d+)',
    r'\1,\n                    autosize: true',
    html
)

# Agregar responsive: true a todos los Plotly.newPlot que no lo tengan
html = re.sub(
    r'Plotly\.newPlot\(([^,]+), ([^,]+), ([^,]+), \{responsive: true\}\)',
    r'Plotly.newPlot(\1, \2, \3, {responsive: true, displayModeBar: true, displaylogo: false})',
    html
)

with open('reporte_web.html', 'w', encoding='utf-8') as f:
    f.write(html)

print("✅ Anchos de gráficas arreglados")
