# Instalación de Kitty y configuración

Esta carpeta contiene una configuración personal para [Kitty](https://sw.kovidgoyal.net/kitty/), un emulador de terminal. Incluye ajustes de fuente, tamaño de ventana, márgenes, pestañas y atajos de teclado, además de varios temas de color.

## Archivos

- [`kitty.conf`](kitty.conf): configuración principal. Actualmente incluye el tema `decay.conf`.
- [`decay.conf`](decay.conf), [`eldritch.conf`](eldritch.conf) y [`oxocarbon.conf`](oxocarbon.conf): temas alternativos. Para cambiar de tema, comenta la línea `include` activa en `kitty.conf` y habilita la del tema que quieras.

## Instalar la configuración

Desde la carpeta del proyecto, ejecuta:

```bash
./config-kitty/copiaArchivos.sh
```

Consulta también la [explicación del script](../README.md).

El script copia esta carpeta a `~/.config/kitty/`. Kitty debe estar instalado para que el script continúe. Si ejecutas el script desde otra ubicación, también funciona porque busca los archivos relativos a su propia ubicación.

Para aplicar cambios, reinicia Kitty o recarga su configuración con `Ctrl+Shift+R`.
