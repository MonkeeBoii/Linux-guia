# Explicación del script para instalar LAMP

Este documento explica [`instalar-lamp.sh`](../instalar-lamp.sh). El script instala y pone en marcha Apache, MySQL y PHP en Ubuntu Server. El propio script enlaza a esta explicación en su comentario inicial.

## ¿Qué significa LAMP?

LAMP es el conjunto de programas que permite alojar sitios web dinámicos:

- **L**inux: el sistema operativo (en este caso, Ubuntu Server).
- **A**pache: el servidor web que recibe las peticiones del navegador y entrega páginas.
- **M**ySQL: el sistema gestor de bases de datos.
- **P**HP: el lenguaje que puede generar páginas web y comunicarse con la base de datos.

## Explicación línea por línea

### Intérprete y opciones de seguridad

```bash
#!/usr/bin/env bash
```

Indica que el archivo debe ejecutarse con Bash. `/usr/bin/env` busca dónde está instalado ese intérprete en el sistema.

```bash
set -Eeuo pipefail
```

Activa opciones para detectar errores antes:

- `-E`: permite que ciertos controladores de errores también se apliquen dentro de funciones y subshells.
- `-e`: detiene el script si un comando falla.
- `-u`: trata como error el uso de una variable que no tiene valor definido.
- `pipefail`: hace que una tubería como `comando1 | comando2` falle si falla cualquiera de sus comandos, no solo el último.

### Comentarios de uso

```bash
# Instala Apache, MySQL y PHP en Ubuntu Server.
# Ejecuta: chmod +x instalar-lamp.sh && ./instalar-lamp.sh
```

Las líneas que empiezan por `#` (salvo la primera, que es especial) son comentarios: Bash no las ejecuta. La segunda muestra cómo dar permiso de ejecución con `chmod +x` y luego iniciar el script.

### Comprobar permisos de administrador

```bash
if [[ "${EUID}" -eq 0 ]]; then
  SUDO=()
elif command -v sudo >/dev/null 2>&1; then
  SUDO=(sudo)
else
  echo "Error: ejecuta como root o instala sudo para continuar." >&2
  exit 1
fi
```

Instalar paquetes y activar servicios requiere permisos de administrador.

- `EUID` contiene el identificador del usuario efectivo. El valor `0` corresponde a `root`.
- `[[ ... ]]` evalúa una condición de Bash; `-eq` compara números.
- Si ya se ejecuta como `root`, `SUDO` queda como una lista vacía.
- `command -v sudo` comprueba si el comando `sudo` existe. `>/dev/null 2>&1` oculta tanto la salida normal como los mensajes de error de esa comprobación.
- Si `sudo` existe, se guarda en `SUDO` para anteponerlo a los comandos administrativos.
- Si no hay ni `root` ni `sudo`, `echo` muestra un error. `>&2` lo envía al canal de errores y `exit 1` termina el script indicando que hubo un fallo.

### Comprobar el archivo de identificación del sistema

```bash
if [[ ! -r /etc/os-release ]]; then
  echo "Error: no se pudo identificar el sistema operativo." >&2
  exit 1
fi
```

`/etc/os-release` contiene datos del sistema operativo. `-r` comprueba que el archivo se pueda leer; `!` invierte la condición. Si no está disponible, el script se detiene con un mensaje.

### Leer y verificar el sistema operativo

```bash
# shellcheck disable=SC1091
source /etc/os-release
if [[ "${ID:-}" != "ubuntu" ]]; then
  echo "Error: este script está preparado para Ubuntu Server." >&2
  exit 1
fi
```

- `source` carga las variables declaradas en `/etc/os-release`, incluida `ID`.
- El comentario `shellcheck disable=SC1091` pide a ShellCheck que no marque esa carga como un error: el archivo es del sistema y su ruta puede no existir en el equipo donde se analiza el script.
- `${ID:-}` usa el valor de `ID` si está definido, o una cadena vacía si no lo está.
- Si el identificador no es `ubuntu`, el script avisa y se detiene para evitar instalar en un sistema no previsto.

### Actualizar la lista de paquetes

```bash
echo "Actualizando la lista de paquetes..."
"${SUDO[@]}" apt update
```

`echo` informa de lo que va a hacer el script. `apt update` descarga la información más reciente de los paquetes disponibles desde los repositorios configurados; por sí solo no actualiza todos los programas instalados.

`"${SUDO[@]}"` expande la lista `SUDO` como argumentos separados: si está vacía, ejecuta `apt` directamente; si contiene `sudo`, ejecuta `sudo apt`.

### Instalar los componentes LAMP

```bash
echo "Instalando Apache, MySQL y PHP..."
"${SUDO[@]}" env DEBIAN_FRONTEND=noninteractive apt install -y \
  apache2 \
  mysql-server \
  php \
  libapache2-mod-php \
  php-mysql
```

- `apt install` instala paquetes.
- `-y` responde automáticamente «sí» a las confirmaciones de APT.
- `env DEBIAN_FRONTEND=noninteractive` evita que los paquetes abran preguntas interactivas durante la instalación. No configura por sí mismo contraseñas ni ajustes de seguridad.
- La barra invertida `\` al final de una línea permite continuar el mismo comando en la siguiente línea.
- `apache2` es el servidor web Apache.
- `mysql-server` instala el servidor de base de datos MySQL.
- `php` instala PHP.
- `libapache2-mod-php` permite que Apache procese archivos PHP mediante el módulo correspondiente.
- `php-mysql` permite que PHP se conecte con MySQL.

### Activar los servicios

```bash
echo "Habilitando e iniciando los servicios..."
"${SUDO[@]}" systemctl enable --now apache2
"${SUDO[@]}" systemctl enable --now mysql
```

`systemctl` administra servicios de Linux. En cada línea, `enable` los configura para que se inicien al arrancar el servidor, y `--now` también los inicia inmediatamente. Se hace para Apache y MySQL.

### Mostrar versiones instaladas

```bash
echo
echo "Instalación terminada. Versiones instaladas:"
apache2 -v | head -n 1
php --version | head -n 1
mysql --version
```

Un `echo` sin texto deja una línea en blanco. Los comandos siguientes muestran las versiones de Apache, PHP y MySQL:

- `apache2 -v` imprime información de Apache; `|` envía esa salida a `head`.
- `head -n 1` muestra solo la primera línea.
- `php --version` muestra la versión de PHP; de nuevo se conserva solo la primera línea.
- `mysql --version` muestra la versión del cliente de MySQL.

### Ubicación web y comprobación

```bash
echo
echo "Apache sirve archivos desde /var/www/html."
echo "Puedes comprobarlo desde el servidor con: curl http://localhost"
```

El directorio habitual que Apache publica por defecto es `/var/www/html`. El comando sugerido, `curl http://localhost`, solicita la página al propio servidor y muestra la respuesta en la terminal. Si `curl` no está instalado, se puede instalar con `sudo apt install curl` o probar desde un navegador usando la dirección IP del servidor.

## Resumen del orden

1. Comprueba los permisos y que el sistema sea Ubuntu.
2. Actualiza la información de paquetes de APT.
3. Instala Apache, MySQL y los paquetes de PHP necesarios.
4. Inicia los servicios y los configura para el próximo arranque.
5. Muestra las versiones y cómo comprobar Apache.
