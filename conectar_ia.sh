#!/bin/bash

# Limpiar la pantalla para que sea cómodo de leer
clear

echo "=========================================================="
echo "      🤖 SCRIPT DE REACTIVACIÓN INTELIGENTE DE IA 🤖"
echo "=========================================================="
echo ""

# -------------------------------------------------------------------
# PASO 1: Desmontar conexiones colgadas
# -------------------------------------------------------------------
echo "[1/4] Limpiando accesos antiguos del SSD..."
# Desmontamos la ruta por si se quedó congelada en el reinicio.
sudo umount /media/ssd_windows 2>/dev/null
echo "✔️  Limpieza completada."
echo ""

# -------------------------------------------------------------------
# PASO 2: Montar el SSD con permisos abiertos de Linux
# -------------------------------------------------------------------
echo "[2/4] Abriendo ventana hacia el SSD de Windows (WinterOS)..."
# Montamos la partición nvme0n1p3 usando umask=000 para que el 
# usuario del sistema 'ollama' tenga permisos totales de lectura.
sudo mount -t ntfs-3g -o rw,user,exec,umask=000 /dev/nvme0n1p3 /media/ssd_windows

# Verificación interna: ¿Existe realmente la carpeta dentro del montaje?
if [ -d "/media/ssd_windows/Users/WinterOS/.ollama" ]; then
    echo "✔️  SSD conectado exitosamente. ¡La ventana está abierta!"
else
    echo "❌ ERROR: No se pudo conectar con el SSD de Windows."
    echo "Asegúrate de que la partición /dev/nvme0n1p3 sea la correcta."
    exit 1
fi
echo ""

# -------------------------------------------------------------------
# PASO 3: Reiniciar el motor de Ollama
# -------------------------------------------------------------------
echo "[3/4] Reiniciando el motor de Ollama en Debian..."
# Recargamos los archivos de configuración y encendemos el servicio.
sudo systemctl daemon-reload
sudo systemctl restart ollama

# Le damos 3 segundos al servidor para que termine de despertar
sleep 3
echo "✔️  Comandos de servicio enviados."
echo ""

# -------------------------------------------------------------------
# PASO 4: SISTEMA DE DIAGNÓSTICO INTELIGENTE (¿Funcionó?)
# -------------------------------------------------------------------
echo "[4/4] Verificando el estado de la conexión interna..."

# El script intenta hacer una consulta interna al puerto de Ollama (11434)
# para ver si responde "Ollama is running" de forma real.
if curl -s http://localhost:11434 > /dev/null; then
    echo "=========================================================="
    echo " 🎉 ¡SE REACTIVÓ CON ÉXITO TU IA LOCAL EN DEBIAN! 🎉"
    echo "=========================================================="
    echo ""
    echo "Tus modelos listos en el SSD de Windows son:"
    echo "----------------------------------------------------------"
    ollama list
    echo "----------------------------------------------------------"
    echo "💡 Ya puedes abrir OpenCode y empezar a programar gratis."
else
    echo "=========================================================="
    echo "  ❌ LA IA NO SE PUDO REACTIVAR CORRECTAMENTE"
    echo "=========================================================="
    echo "El servidor de Ollama no responde en el puerto 11434."
    echo "Revisa la ruta en: sudo systemctl edit ollama.service"
fi
