# Configuración de Zsh

Esta carpeta contiene dos archivos relacionados con Zsh y el prompt de Powerlevel10k:

- [`zsh-config.txt`](zsh-config.txt): alias personales (`la`, `ll` y `vi`). El script de instalación añade su contenido a `~/.zshrc` una sola vez.
- [`.p10k.zsh`](.p10k.zsh): configuración del prompt de Powerlevel10k, que el script copia a `~/.p10k.zsh`.

## Requisitos

Debes tener Zsh instalado. Para que el prompt de Powerlevel10k se vea correctamente, también necesitas tener instalado y configurado ese tema para Zsh.

## Instalar

Desde la carpeta del proyecto, ejecuta:

```bash
./config-kitty/copiaArchivos.sh
```

Consulta también la [explicación del script](../README.md).

Después, abre una nueva terminal Zsh para cargar los cambios. Si ya tenías alias con esos nombres, revisa `~/.zshrc` para evitar definiciones duplicadas.

El script reemplaza `~/.p10k.zsh` con el archivo de esta carpeta. Guarda una copia de tu configuración anterior si quieres conservarla.
