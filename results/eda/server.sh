#!/bin/bash
# Simple HTTP server para ver el reporte HTML sin problemas de CORS

echo "🚀 Iniciando servidor HTTP en puerto 8000..."
echo "📊 Abre tu navegador en: http://localhost:8000/reporte_interactivo.html"
echo ""
echo "Presiona Ctrl+C para detener el servidor"
echo ""

# Cambiar al directorio del reporte
cd "$(dirname "$0")"

# Iniciar servidor Python
if command -v python3 &> /dev/null; then
    python3 -m http.server 8000
elif command -v python &> /dev/null; then
    python -m SimpleHTTPServer 8000
else
    echo "❌ Error: Python no está instalado"
    exit 1
fi
