# Explicación del script de configuración

Este documento explica [`copiaArchivos.sh`](copiaArchivos.sh), que copia la configuración de Kitty y Zsh incluida en esta carpeta al directorio personal del usuario. La guía de instalación también está en [Kitty](kitty/README.md) y [Zsh](zsh-config/README.md).

## Antes de ejecutarlo

El script requiere que `kitty` y `zsh` estén instalados y disponibles en `PATH`. Ejecútalo desde cualquier directorio con:

```bash
./config-kitty/copiaArchivos.sh
```

Si no tiene permiso de ejecución, primero usa `chmod +x config-kitty/copiaArchivos.sh`.

## Explicación del código

### Intérprete y manejo de errores

```bash
#!/usr/bin/env bash
set -euo pipefail
```

La primera línea indica que el archivo se ejecuta con Bash. Las opciones hacen que el script termine si un comando falla (`-e`), si intenta usar una variable no definida (`-u`) o si falla algún comando de una tubería (`pipefail`).

### Calcular las rutas

```bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
ZSHRC="$HOME/.zshrc"
P10K_CONFIG="$HOME/.p10k.zsh"
MARKER="# >>> configuración Linux del proyecto >>>"
```

- `BASH_SOURCE[0]` señala el archivo del script. `dirname` obtiene su carpeta y `cd` más `pwd` la convierte en una ruta absoluta. Así encuentra los archivos del proyecto aunque se ejecute desde otra carpeta.
- `CONFIG_DIR` usa `XDG_CONFIG_HOME` si está definida; si no, usa `~/.config`.
- `ZSHRC` apunta al archivo de inicio de Zsh del usuario.
- `P10K_CONFIG` apunta al archivo de configuración de Powerlevel10k.
- `MARKER` es una frase que sirve para reconocer si el bloque del proyecto ya se añadió a `.zshrc`.

`$(...)` ejecuta un comando y sustituye la expresión por su salida. `${variable:-valor}` elige `valor` cuando la variable no existe o está vacía.

### Verificar Kitty y Zsh

```bash
if ! command -v kitty >/dev/null 2>&1; then
  printf 'Error: Kitty no está instalado o no está en PATH.\n' >&2
  exit 1
fi

if ! command -v zsh >/dev/null 2>&1; then
  printf 'Error: Zsh no está instalado o no está en PATH.\n' >&2
  exit 1
fi
```

`command -v` comprueba si el programa se puede encontrar en `PATH`. `!` invierte el resultado. Si falta un requisito, `printf` muestra el error en el canal de errores (`>&2`) y `exit 1` termina el script con un código que indica fallo. `>/dev/null` descarta la salida normal de la comprobación.

### Copiar los archivos

```bash
mkdir -p "$CONFIG_DIR"
cp -a "$SCRIPT_DIR/kitty" "$CONFIG_DIR/"
cp "$SCRIPT_DIR/zsh-config/.p10k.zsh" "$P10K_CONFIG"
```

- `mkdir -p` crea el directorio de configuración si hace falta; no falla si ya existe.
- `cp -a` copia la carpeta `kitty` y conserva sus atributos. El destino queda como `~/.config/kitty/` (o dentro de `XDG_CONFIG_HOME` si está definido).
- `cp` copia `.p10k.zsh` a `~/.p10k.zsh`. Si ese archivo ya existía, lo reemplaza; conviene guardar una copia antes si se quiere conservar la configuración previa.

### Añadir la configuración de Zsh una sola vez

```bash
if ! grep -Fq "$MARKER" "$ZSHRC" 2>/dev/null; then
  {
    printf '\n%s\n' "$MARKER"
    cat "$SCRIPT_DIR/zsh-config/zsh-config.txt"
    printf '\n# <<< configuración Linux del proyecto <<<\n'
  } >> "$ZSHRC"
fi
```

`grep -Fq` busca el marcador como texto literal y sin imprimir resultados. Si no lo encuentra, el script prepara un bloque: escribe el marcador, añade el contenido de `zsh-config.txt` con `cat` y escribe una línea final de comentario. Las llaves agrupan esas órdenes y `>>` agrega su salida al final de `.zshrc`, sin borrar el contenido anterior.

La comprobación evita volver a agregar el bloque en ejecuciones posteriores. Si `.zshrc` no existe, la redirección lo crea. `2>/dev/null` oculta el error de `grep` que puede aparecer cuando el archivo aún no existe.

### Mensaje final

```bash
printf 'Configuración de Kitty y Zsh copiada. Abre una nueva terminal Zsh para cargar los cambios.\n'
```

Informa que terminó. Hay que abrir una terminal nueva de Zsh para que lea los cambios de `.zshrc`.

## Archivos que modifica

- Crea o actualiza `~/.config/kitty/` (o la ruta definida por `XDG_CONFIG_HOME`).
- Copia y puede reemplazar `~/.p10k.zsh`.
- Añade un bloque a `~/.zshrc` si todavía no encuentra el marcador.

El script solo copia archivos del proyecto y modifica la configuración del usuario actual; no instala Kitty ni Zsh. Para la guía de LAMP, consulta [`scripts/instalar-lamp.sh`](../scripts/instalar-lamp.sh) y su [explicación](../docs/instalar-lamp.md).
