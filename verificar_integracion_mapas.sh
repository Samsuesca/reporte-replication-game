#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# Script de Verificación: Integración de Mapas en Reporte HTML
# ═══════════════════════════════════════════════════════════════════════════════

echo "🔍 Verificando integración de mapas en reporte HTML..."
echo ""

# Colores para output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Contador de errores
ERRORS=0

# ───────────────────────────────────────────────
# 1. Verificar archivos de mapas
# ───────────────────────────────────────────────
echo "📁 1. Verificando archivos de mapas..."

MAPS_DIR="reporte/images/maps"

if [ -d "$MAPS_DIR" ]; then
    echo -e "${GREEN}✓${NC} Directorio de mapas existe"

    # Contar archivos
    PNG_COUNT=$(ls -1 "$MAPS_DIR"/*.png 2>/dev/null | wc -l | tr -d ' ')
    GIF_COUNT=$(ls -1 "$MAPS_DIR"/*.gif 2>/dev/null | wc -l | tr -d ' ')

    echo "  📊 Archivos PNG: $PNG_COUNT (esperado: 13)"
    echo "  🎬 Archivos GIF: $GIF_COUNT (esperado: 3)"

    if [ "$PNG_COUNT" -eq 13 ] && [ "$GIF_COUNT" -eq 3 ]; then
        echo -e "${GREEN}✓${NC} Todos los archivos de mapas presentes"
    else
        echo -e "${RED}✗${NC} Faltan archivos de mapas"
        ERRORS=$((ERRORS + 1))
    fi
else
    echo -e "${RED}✗${NC} Directorio de mapas no existe: $MAPS_DIR"
    ERRORS=$((ERRORS + 1))
fi

echo ""

# ───────────────────────────────────────────────
# 2. Verificar partial HTML
# ───────────────────────────────────────────────
echo "📄 2. Verificando partial HTML..."

PARTIAL_FILE="reporte/partials/mapas.html"

if [ -f "$PARTIAL_FILE" ]; then
    echo -e "${GREEN}✓${NC} Partial mapas.html existe"

    # Verificar tamaño
    SIZE=$(wc -c < "$PARTIAL_FILE" | tr -d ' ')
    echo "  📏 Tamaño: $SIZE bytes"

    if [ "$SIZE" -gt 10000 ]; then
        echo -e "${GREEN}✓${NC} Partial tiene contenido suficiente"
    else
        echo -e "${YELLOW}⚠${NC} Partial parece demasiado pequeño"
    fi
else
    echo -e "${RED}✗${NC} Partial mapas.html no encontrado"
    ERRORS=$((ERRORS + 1))
fi

echo ""

# ───────────────────────────────────────────────
# 3. Verificar index.html
# ───────────────────────────────────────────────
echo "🏠 3. Verificando index.html..."

INDEX_FILE="reporte/index.html"

if [ -f "$INDEX_FILE" ]; then
    echo -e "${GREEN}✓${NC} index.html existe"

    # Verificar que tiene el tab de mapas
    if grep -q 'data-tab="mapas"' "$INDEX_FILE"; then
        echo -e "${GREEN}✓${NC} Botón de navegación 'Mapas' encontrado"
    else
        echo -e "${RED}✗${NC} Botón de navegación 'Mapas' NO encontrado"
        ERRORS=$((ERRORS + 1))
    fi

    # Verificar contenedor
    if grep -q 'id="mapas"' "$INDEX_FILE"; then
        echo -e "${GREEN}✓${NC} Contenedor div#mapas encontrado"
    else
        echo -e "${RED}✗${NC} Contenedor div#mapas NO encontrado"
        ERRORS=$((ERRORS + 1))
    fi
else
    echo -e "${RED}✗${NC} index.html no encontrado"
    ERRORS=$((ERRORS + 1))
fi

echo ""

# ───────────────────────────────────────────────
# 4. Verificar estructura de directorios
# ───────────────────────────────────────────────
echo "📂 4. Verificando estructura de directorios..."

DIRS=("reporte/css" "reporte/js" "reporte/partials" "reporte/images")

for DIR in "${DIRS[@]}"; do
    if [ -d "$DIR" ]; then
        echo -e "${GREEN}✓${NC} $DIR"
    else
        echo -e "${RED}✗${NC} $DIR NO existe"
        ERRORS=$((ERRORS + 1))
    fi
done

echo ""

# ───────────────────────────────────────────────
# 5. Verificar mapas específicos importantes
# ───────────────────────────────────────────────
echo "🗺️  5. Verificando mapas principales..."

MAIN_MAPS=(
    "panel_lfpr_3periodos.png"
    "panel_cambios_lfpr_hpi.png"
    "lfpr_evolution.gif"
    "hpi_evolution.gif"
)

for MAP in "${MAIN_MAPS[@]}"; do
    if [ -f "$MAPS_DIR/$MAP" ]; then
        SIZE=$(ls -lh "$MAPS_DIR/$MAP" | awk '{print $5}')
        echo -e "${GREEN}✓${NC} $MAP ($SIZE)"
    else
        echo -e "${RED}✗${NC} $MAP NO encontrado"
        ERRORS=$((ERRORS + 1))
    fi
done

echo ""

# ───────────────────────────────────────────────
# 6. Verificar scripts originales de generación
# ───────────────────────────────────────────────
echo "⚙️  6. Verificando scripts de generación..."

SCRIPTS=("programs/S1_Mapas.R" "programs/S2_Mapas_Panel_Comparativo.R")

for SCRIPT in "${SCRIPTS[@]}"; do
    if [ -f "$SCRIPT" ]; then
        echo -e "${GREEN}✓${NC} $SCRIPT"
    else
        echo -e "${RED}✗${NC} $SCRIPT NO encontrado"
        ERRORS=$((ERRORS + 1))
    fi
done

echo ""

# ───────────────────────────────────────────────
# 7. Verificar documentación
# ───────────────────────────────────────────────
echo "📚 7. Verificando documentación..."

DOCS=(
    "results/maps/README.md"
    "results/maps/GUIA_USO_MAPAS.md"
    "MAPAS_GENERADOS_RESUMEN.md"
    "INTEGRACION_MAPAS_HTML.md"
)

for DOC in "${DOCS[@]}"; do
    if [ -f "$DOC" ]; then
        echo -e "${GREEN}✓${NC} $DOC"
    else
        echo -e "${YELLOW}⚠${NC} $DOC NO encontrado (opcional)"
    fi
done

echo ""

# ───────────────────────────────────────────────
# RESUMEN FINAL
# ───────────────────────────────────────────────
echo "═══════════════════════════════════════════════════════════"
echo "RESUMEN DE VERIFICACIÓN"
echo "═══════════════════════════════════════════════════════════"
echo ""

if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✅ VERIFICACIÓN EXITOSA${NC}"
    echo ""
    echo "Todos los componentes están en su lugar."
    echo "El reporte está listo para usar."
    echo ""
    echo "Para ver el reporte:"
    echo "  cd reporte && open index.html"
    echo ""
    echo "Para deployment en Netlify:"
    echo "  Visita: https://app.netlify.com/drop"
    echo "  Arrastra la carpeta: reporte/"
    echo ""
else
    echo -e "${RED}❌ VERIFICACIÓN FALLÓ${NC}"
    echo ""
    echo "Se encontraron $ERRORS errores."
    echo "Por favor, revisa los mensajes anteriores."
    echo ""
fi

echo "═══════════════════════════════════════════════════════════"
