# INSTALAR-OLLAMA-LOCAL-EN-SSD-WINDOWS

# 🚀 Configuración de IA Local (Qwen 3.5) en Dual Boot (Windows / Debian)

Este documento detalla los pasos seguidos para configurar un entorno de Inteligencia Artificial local compartiendo el almacenamiento de modelos entre **Windows (SSD de 250GB)** y **Linux Debian (HDD de 485GB)** de forma eficiente, sin duplicar archivos y maximizando la velocidad del hardware.

## 🛠️ Fase 1: Configuración en Windows (Almacenamiento Nativo)
Para garantizar la velocidad de carga de los modelos, la IA se instaló de forma nativa en la unidad de estado sólido (SSD).

1. **Instalación de Ollama:**  
   Se abrió PowerShell como Administrador y se descargó el software oficial mediante el comando:
   ```powershell
   
irm https://ollama.com/install.ps1 | iex

2. **Descarga de Modelos Multimodales (Texto/Imagen):**  
   Se descargar modelos AI locales
   
   Comandos ejecutados:
   powershell
   
   ollama run qwen3.5:9b
   
   ollama run qwen3.5:4b

   
   *Nota: Los archivos se almacenaron automáticamente en el SSD en la ruta `C:\Users\WinterOS\.ollama\models`.*

## 🐧 Fase 2: Configuración del "Puente" en Linux Debian
El objetivo principal fue "leer" el libro de la IA guardado en la habitación de Windows desde Linux, sin clonar ni gastar espacio extra en el HDD lento.

1. **Preparación del Driver NTFS:**  
   Se instaló el soporte para interactuar de forma segura con el sistema de archivos de Windows:
   ```bash
   sudo apt update && sudo apt install ntfs-3g -y
   ```
2. **Creación de la "Ventana" (Punto de Montaje):**  
   Se creó una carpeta vacía de 0 bytes en Debian para que funcione como acceso directo hacia el SSD:
   ```bash
   sudo mkdir -p /media/ssd_windows
   ```
3. **Montaje del SSD de Windows:**  
   Se enganchó la partición principal del SSD (`nvme0n1p3`) en la carpeta creada:
   ```bash
   sudo mount -t ntfs-3g /dev/nvme0n1p3 /media/ssd_windows
   ```
4. **Verificación de Estructura:**  
   Se comprobó que Debian lograba ingresar al usuario de Windows con éxito:
   ```bash
   ls /media/ssd_windows/Users
   # Resultado exitoso: carpeta 'WinterOS' detectada.
   ```

---

## 🧩 Fase 3: Enlace del Motor de Ollama en Debian (Pendiente de finalizar)
Pasos lógicos para conectar el servicio de Linux al almacén del SSD:

1. **Instalación del comando Ollama en Debian:**
   bash
   
   curl -fsSL https://ollama.com/install.sh | sh
   
3. **Redirección de Variables de Entorno:**  
   Modificar el servicio del sistema para que no use la carpeta `/home` del HDD:
   bash
   
   sudo systemctl edit ollama.service
   
   Añadir en el editor de texto:
   ini
   [Service]
   
   Environment="OLLAMA_MODELS=/media/ssd_windows/Users/WinterOS/.ollama/models"
   
5. **Aplicación de Cambios:**
   bash
   
   sudo systemctl daemon-reload && sudo systemctl restart ollama

---

## 🎨 Optimización para Editores de Código (OpenCode / VS Code)
Para evitar que el modelo de autocompletado (`4b`) provoque retrasos o bucles infinitos de pensamiento (`Thinking...`), se utiliza la extensión **Continue** configurando el archivo `config.json` con parámetros rígidos de parada:

```json
{
  "models": [
    {
      "title": "Qwen 3.5 9B (Chat/Visión)",
      "provider": "ollama",
      "model": "qwen3.5:9b"
    }
  ],
  "tabAutocompleteModel": {
    "title": "Qwen 3.5 4B (Autocompletado Rápido)",
    "provider": "ollama",
    "model": "qwen3.5:4b",
    "completionOptions": {
      "stop": ["<think>", "</think>"],
      "temperature": 0.0
    }
  }
}
```

---
🏁 *¡Configuración limpia, híbrida y sin pérdida de rendimiento!*
