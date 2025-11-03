#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# Servidor Local para Reporte HTML
# ═══════════════════════════════════════════════════════════════════════════════

echo "🚀 Iniciando servidor local para el reporte..."
echo ""
echo "📍 Directorio: $(pwd)"
echo ""

# Verificar si estamos en el directorio correcto
if [ ! -f "index.html" ]; then
    echo "❌ Error: No se encuentra index.html"
    echo "   Asegúrate de ejecutar este script desde: trabajo/reporte/"
    exit 1
fi

# Función para detectar si un puerto está en uso
port_in_use() {
    lsof -Pi :$1 -sTCP:LISTEN -t >/dev/null 2>&1
}

# Buscar puerto disponible
PORT=8000
while port_in_use $PORT; do
    PORT=$((PORT + 1))
done

echo "🌐 Puerto seleccionado: $PORT"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Servidor iniciado exitosamente!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📱 Abre el reporte en tu navegador:"
echo ""
echo "   🔗 http://localhost:$PORT"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "💡 Instrucciones:"
echo "   1. Copia la URL de arriba"
echo "   2. Pégala en tu navegador (Brave, Chrome, Firefox, etc.)"
echo "   3. Navega por los tabs del reporte"
echo ""
echo "⚠️  Para detener el servidor:"
echo "   Presiona Ctrl+C"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Abrir navegador automáticamente (opcional)
sleep 2
open "http://localhost:$PORT" 2>/dev/null || echo "💻 Abre manualmente: http://localhost:$PORT"

# Iniciar servidor
python3 -m http.server $PORT
