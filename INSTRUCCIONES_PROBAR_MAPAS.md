# 🧪 Instrucciones para Probar el Tab de Mapas

## ✅ Problema Resuelto

**Issue**: El tab de Mapas no funcionaba - se quedaba en Overview
**Causa**: Faltaba el mapeo `'Mapas': 'mapas'` en la función `getTabNameFromButton()` del archivo `js/scripts.js`
**Solución**: ✅ Agregado el mapeo correcto

---

## 🚀 Cómo Probar el Reporte

### Opción 1: Abrir Directamente (Recomendado)

```bash
cd ~/Documents/Maestria/ReplicationGames/trabajo/reporte
open index.html
```

### Opción 2: Usar un Servidor Local

Si tienes problemas con CORS o carga de archivos:

```bash
cd ~/Documents/Maestria/ReplicationGames/trabajo/reporte

# Con Python 3:
python3 -m http.server 8000

# Con Python 2:
python -m SimpleHTTPServer 8000

# Luego abrir en navegador:
# http://localhost:8000
```

---

## ✅ Checklist de Pruebas

### 1. Navegación Principal

- [ ] Abrir `index.html` en el navegador
- [ ] Ver que Overview carga correctamente
- [ ] Click en tab "🗺️ Mapas"
- [ ] Verificar que el contenido cambia (no se queda en Overview)
- [ ] Ver que aparecen 4 subtabs: Principales, Evolución, Mecanismo, Controles

### 2. Navegación entre Subsecciones de Mapas

- [ ] Click en "🎯 Mapas Principales"
  - Debe mostrar 3 figuras principales
  - Panel LFPR 3 periodos
  - Panel cambios LFPR y HPI
  - Mapa individual de cambios

- [ ] Click en "📈 Evolución Temporal"
  - Debe mostrar GIF animado de LFPR
  - Grilla de 3 mapas estáticos

- [ ] Click en "⚙️ Mecanismo"
  - Panel LFPR vs HPI
  - GIF animado de HPI
  - Grilla de 2 mapas HPI

- [ ] Click en "🎛️ Variables de Control"
  - Panel de controles
  - GIF animado de homeownership
  - Grilla de 2 mapas

### 3. Funcionalidad de Mapas

- [ ] Todas las imágenes cargan correctamente (sin iconos rotos)
- [ ] GIFs se animan automáticamente
- [ ] Hover sobre mapas muestra efecto zoom
- [ ] Captions son legibles
- [ ] Títulos y subtítulos se muestran correctamente

### 4. Navegación de Regreso

- [ ] Click en otro tab (ej. "📊 EDA y Calidad")
- [ ] Regresar a "🗺️ Mapas"
- [ ] Verificar que mantiene la última subsección visitada

### 5. Responsive Design

- [ ] Redimensionar ventana del navegador
- [ ] Verificar que mapas se adaptan
- [ ] Probar en modo móvil (DevTools: Cmd+Opt+I → Toggle device toolbar)

---

## 🐛 Troubleshooting

### Problema: El tab de Mapas sigue sin funcionar

**Soluciones**:

1. **Limpiar caché del navegador**:
   - Chrome: Cmd+Shift+R (Mac) o Ctrl+Shift+R (Windows)
   - Safari: Cmd+Opt+E, luego Cmd+R
   - Firefox: Ctrl+Shift+R

2. **Verificar consola de desarrollador**:
   - Abrir DevTools: Cmd+Opt+I (Mac) o F12 (Windows)
   - Ver si hay errores en la pestaña "Console"
   - Buscar errores relacionados con `mapas.html` o rutas de archivos

3. **Verificar que archivos existen**:
   ```bash
   ls -la reporte/partials/mapas.html
   ls -la reporte/images/maps/ | wc -l  # Debe mostrar 16
   ```

### Problema: Imágenes no cargan (iconos rotos)

**Causa**: Las rutas de las imágenes son relativas a `partials/`

**Solución**: Verificar que las rutas en `mapas.html` sean:
```html
<img src="images/maps/panel_lfpr_3periodos.png" ...>
```

No:
```html
<img src="../images/maps/panel_lfpr_3periodos.png" ...>
```

### Problema: GIFs no se animan

**Solución**:
- Recargar la página (Cmd+R)
- Verificar que archivos GIF existen
- Algunos navegadores pausan GIFs en pestañas inactivas

---

## 🎯 Qué Deberías Ver

### Al hacer click en "🗺️ Mapas":

1. **Título principal**: "🗺️ Visualización Geográfica del Efecto"
2. **4 botones de subtabs** debajo del título
3. **Contenido de "Mapas Principales"** por defecto:
   - Insight box (fondo amarillo claro)
   - Panel LFPR 3 periodos (imagen grande)
   - Panel cambios LFPR y HPI (imagen grande)
   - Mapa individual de cambios (imagen grande)

### Señales de que funciona correctamente:

✅ El contenido cambia al hacer click (no se queda en Overview)
✅ Aparecen imágenes de mapas (no iconos rotos)
✅ Los GIFs se animan
✅ Los subtabs funcionan (cambia contenido entre subsecciones)
✅ No hay errores en la consola de desarrollador

---

## 📸 Screenshots Esperados

### Vista del Tab de Mapas:
```
┌─────────────────────────────────────────┐
│  🗺️ Visualización Geográfica del Efecto │
│                                         │
│  [🎯 Principales] [📈 Evolución]        │
│  [⚙️ Mecanismo] [🎛️ Controles]          │
│                                         │
│  💡 Insight: Texas experimenta...       │
│                                         │
│  ┌─────────────────────────────────┐   │
│  │                                 │   │
│  │    [MAPA LFPR 3 PERIODOS]       │   │
│  │                                 │   │
│  └─────────────────────────────────┘   │
│  Figura 1: Evolución de LFPR...        │
└─────────────────────────────────────────┘
```

---

## 🔄 Si Necesitas Regenerar Todo

### 1. Regenerar mapas:
```bash
cd ~/Documents/Maestria/ReplicationGames/trabajo
Rscript programs/S1_Mapas.R
Rscript programs/S2_Mapas_Panel_Comparativo.R
```

### 2. Copiar al reporte:
```bash
cp results/maps/static/*.png reporte/images/maps/
cp results/maps/animated/*.gif reporte/images/maps/
```

### 3. Verificar:
```bash
ls -1 reporte/images/maps/ | wc -l  # Debe mostrar 16
```

---

## ✅ Confirmación Final

Si puedes hacer todas estas acciones sin errores, la integración está **100% funcional**:

1. ✅ Abrir `index.html`
2. ✅ Click en "🗺️ Mapas" (contenido cambia)
3. ✅ Ver mapas cargados correctamente
4. ✅ Navegar entre las 4 subsecciones
5. ✅ GIFs se animan
6. ✅ No hay errores en consola

---

**¡El reporte está listo para usar! 🎉**

**Próximo paso**: Deployment en Netlify para compartir online.

---

**Última actualización**: 25 de octubre de 2025
**Contacto**: ssuescario@eafit.edu.co
