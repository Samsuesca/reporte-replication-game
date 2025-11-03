# 🔧 Solución al Problema CORS

## 🐛 El Problema

Brave (y otros navegadores) bloquearon la carga de archivos locales por política CORS:

```
Access to fetch at 'file:///.../partials/mapas.html' from origin 'null'
has been blocked by CORS policy
```

## ✅ La Solución: Usar Servidor Local

Los navegadores modernos **requieren** un servidor HTTP para cargar archivos dinámicamente con `fetch()`. No se puede simplemente abrir `index.html` haciendo doble-click.

---

## 🚀 OPCIÓN 1: Script Automatizado (Más Fácil)

### Paso 1: Abrir Terminal

```bash
cd ~/Documents/Maestria/ReplicationGames/trabajo/reporte
```

### Paso 2: Ejecutar el script

```bash
./iniciar_servidor.sh
```

### Paso 3: Abrir en navegador

El script te dará una URL como:
```
http://localhost:8000
```

Cópiala y pégala en tu navegador (Brave, Chrome, Firefox, Safari).

---

## 🚀 OPCIÓN 2: Comando Manual (Python)

### Con Python 3 (recomendado):

```bash
cd ~/Documents/Maestria/ReplicationGames/trabajo/reporte
python3 -m http.server 8000
```

### Con Python 2:

```bash
cd ~/Documents/Maestria/ReplicationGames/trabajo/reporte
python -m SimpleHTTPServer 8000
```

### Luego abrir en navegador:

```
http://localhost:8000
```

---

## 🚀 OPCIÓN 3: Node.js (si lo tienes instalado)

### Instalar servidor (solo una vez):

```bash
npm install -g http-server
```

### Ejecutar:

```bash
cd ~/Documents/Maestria/ReplicationGames/trabajo/reporte
http-server -p 8000
```

### Abrir en navegador:

```
http://localhost:8000
```

---

## 🚀 OPCIÓN 4: PHP (si lo tienes instalado)

```bash
cd ~/Documents/Maestria/ReplicationGames/trabajo/reporte
php -S localhost:8000
```

---

## ✅ YA ESTÁ CORRIENDO (Opción Rápida)

**¡Buenas noticias!** Ya inicié un servidor para ti en background.

### 🔗 Abre esta URL en tu navegador:

```
http://localhost:8000
```

### Para verificar que está corriendo:

```bash
curl http://localhost:8000 | head -5
```

### Para detenerlo cuando termines:

```bash
# Buscar el proceso
lsof -ti:8000

# Matar el proceso (reemplaza PID con el número que aparece arriba)
kill -9 PID
```

O simplemente:

```bash
pkill -f "http.server 8000"
```

---

## 🎯 Pasos para Usar el Reporte

### 1. Abrir navegador

Abre Brave, Chrome, Firefox, o Safari

### 2. Ir a la URL

```
http://localhost:8000
```

### 3. Navegar por el reporte

- ✅ Click en "🗺️ Mapas" → Debe funcionar ahora
- ✅ Click en "📊 EDA y Calidad" → Debe funcionar
- ✅ Click en "📈 Resultados" → Debe funcionar
- ✅ Todos los tabs deberían cargar correctamente

---

## 🐛 Troubleshooting

### Problema: "Address already in use"

**Causa**: El puerto 8000 ya está siendo usado.

**Solución 1**: Usar otro puerto:

```bash
python3 -m http.server 8001
# Luego abrir: http://localhost:8001
```

**Solución 2**: Matar el proceso existente:

```bash
lsof -ti:8000 | xargs kill -9
python3 -m http.server 8000
```

### Problema: "python3: command not found"

**Solución**: Verificar versión de Python instalada:

```bash
python --version
```

Si tienes Python 2:
```bash
python -m SimpleHTTPServer 8000
```

Si no tienes Python, instalar desde: https://www.python.org/downloads/

### Problema: Página no carga (timeout)

**Verificar que estás en el directorio correcto**:

```bash
pwd
# Debe mostrar: .../trabajo/reporte

ls index.html
# Debe mostrar: index.html
```

Si no estás en el directorio correcto:
```bash
cd ~/Documents/Maestria/ReplicationGames/trabajo/reporte
```

---

## 📱 Acceso desde Otros Dispositivos en la Misma Red

Si quieres ver el reporte en tu teléfono o tablet:

### 1. Obtener tu IP local:

```bash
ipconfig getifaddr en0
# Ejemplo: 192.168.1.100
```

### 2. Iniciar servidor:

```bash
python3 -m http.server 8000
```

### 3. En el otro dispositivo:

Abrir navegador y ir a:
```
http://192.168.1.100:8000
```

(Reemplaza `192.168.1.100` con tu IP)

---

## 🌐 Alternativa: Deployment en Netlify (Para Acceso Permanente)

Si quieres una URL permanente que funcione sin servidor local:

### Opción A: Netlify Drop (Sin cuenta)

1. Ir a: https://app.netlify.com/drop
2. Arrastrar la carpeta `reporte/` completa
3. Obtener URL pública (ej: `https://random-name.netlify.app`)

### Opción B: Netlify CLI (Con cuenta)

```bash
# Instalar Netlify CLI
npm install -g netlify-cli

# Ir al directorio
cd ~/Documents/Maestria/ReplicationGames/trabajo/reporte

# Deploy
netlify deploy --prod

# Seguir instrucciones interactivas
```

### Opción C: GitHub Pages

```bash
# Crear repo en GitHub
# Subir carpeta reporte/
# Activar GitHub Pages en Settings
# URL: https://tu-usuario.github.io/repo-name/
```

---

## ✅ Verificación Final

### Si todo funciona, deberías poder:

1. ✅ Abrir `http://localhost:8000` en navegador
2. ✅ Ver el reporte cargado
3. ✅ Click en "🗺️ Mapas" → Ver mapas cargarse
4. ✅ Click en "📊 EDA y Calidad" → Ver gráficos
5. ✅ Click en "📈 Resultados" → Ver tablas
6. ✅ **Sin errores CORS en consola** (F12)

---

## 🎉 Resumen

**Problema**: CORS bloquea archivos locales
**Solución**: Usar servidor HTTP local
**Más fácil**: `python3 -m http.server 8000` → `http://localhost:8000`

---

## 📞 Comando de Una Línea (Copiar y Pegar)

```bash
cd ~/Documents/Maestria/ReplicationGames/trabajo/reporte && python3 -m http.server 8000
```

Luego abrir en navegador: **http://localhost:8000**

Para detener: **Ctrl+C**

---

**¡El servidor ya está corriendo! Abre http://localhost:8000 en tu navegador ahora mismo.** 🚀
