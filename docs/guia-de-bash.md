# Guía para aprender Bash

**Objetivo:** aprender a usar Bash en la terminal, automatizar tareas
repetitivas y escribir scripts claros y fiables.

Bash es un intérprete de comandos y un lenguaje de scripting muy habitual en
Linux. Esta guía se centra en Bash, no en todos los shells de Unix. Practica
en una carpeta separada y no ejecutes comandos que no entiendas, sobre todo
si borran o sobrescriben archivos.

## Cómo usar esta guía

1. Crea una carpeta para tus prácticas.
2. Escribe y ejecuta los ejemplos; cambia sus datos para entenderlos.
3. Los bloques Bash pueden guardarse en archivos `.sh`; los bloques de
   comandos son instrucciones para la terminal.
4. Prueba los casos normales, los datos vacíos, las rutas inexistentes y los
   nombres con espacios.

Los fragmentos cortos se pegan dentro de un script o en una terminal Bash.
Los ejemplos con `#!/usr/bin/env bash` son archivos completos.

**Meta final:** escribir un script que recorra los archivos de una carpeta,
genere un resumen y controle los errores sin modificar los archivos de
entrada.

### Ruta de estudio sugerida

1. Terminal, comandos, rutas y permisos de ejecución.
2. Variables, comillas, argumentos y entrada del usuario.
3. Condiciones, bucles y funciones.
4. Códigos de salida, tuberías y redirecciones.
5. Validación, diagnóstico y proyecto final.

## Índice

1. [Preparar el entorno](#1-preparar-el-entorno)
2. [Primer script](#2-primer-script)
3. [Variables y comillas](#3-variables-y-comillas)
4. [Argumentos y entrada](#4-argumentos-y-entrada)
5. [Condiciones](#5-condiciones)
6. [Bucles](#6-bucles)
7. [Funciones](#7-funciones)
8. [Códigos de salida, tuberías y redirecciones](#8-códigos-de-salida-tuberías-y-redirecciones)
9. [Símbolos básicos](#9-símbolos-básicos)
10. [Errores y buenas prácticas](#10-errores-y-buenas-prácticas)
11. [Proyecto final](#11-proyecto-final-informe-de-archivos)
12. [Chuleta y recursos](#12-chuleta-y-recursos)

---

## 1. Preparar el entorno

Comprueba que Bash está instalado:

```bash
bash --version
command -v bash
```

En muchas distribuciones Linux ya está disponible. Crea una carpeta para
practicar:

```bash
mkdir -p ~/practicas-bash
cd ~/practicas-bash
```

## 2. Primer script

Crea un archivo `hola.sh`:

```bash
#!/usr/bin/env bash
printf 'Hola, mundo\n'
```

Ejecútalo directamente:

```bash
chmod +x hola.sh
./hola.sh
```

`chmod +x` añade permiso de ejecución. También puedes ejecutarlo con
`bash hola.sh`, sin cambiar permisos. `printf` imprime texto; `\n` añade
un salto de línea. La primera línea, llamada *shebang*, indica qué
intérprete ejecutar.

**Práctica:** imprime tu nombre, la carpeta actual (`pwd`) y una frase.

## 3. Variables y comillas

Asigna valores sin espacios alrededor de `=`. Usa `$` o `${...}` para leer
una variable:

```bash
nombre="Ada Lovelace"
printf 'Hola, %s\n' "$nombre"
printf 'Hola, %s\n' "${nombre}"
```

Las comillas dobles permiten expandir variables y conservan los espacios
como parte de un único argumento. Las comillas simples mantienen el texto
literal:

```bash
printf '%s\n' "$nombre"  # imprime Ada Lovelace
printf '%s\n' '$nombre'   # imprime literalmente $nombre
```

Por eso conviene citar las variables, especialmente las que contienen rutas:
`"$ruta"`. Sin comillas, Bash puede separar el contenido por espacios o
expandir caracteres como `*`.

`nombre="Ada"` es una asignación correcta; `nombre = "Ada"` intentaría
ejecutar un comando llamado `nombre`.

**Práctica:** guarda en una variable una ruta con espacios e imprímela.

## 4. Argumentos y entrada

Al ejecutar `./saludo.sh Ana`, el primer argumento se lee con `$1`.

| Variable | Significado |
| --- | --- |
| `$0` | Nombre o ruta con que se ejecutó el script. |
| `$1`, `$2`, ... | Primer argumento, segundo argumento, etc. |
| `$#` | Cantidad de argumentos. |
| `"$@"` | Todos los argumentos, conservando cada uno por separado. |
| `$?` | Código de salida del último comando. |

Ejemplo completo `saludo.sh`:

```bash
#!/usr/bin/env bash
if [[ $# -lt 1 ]]; then
    printf 'Uso: %s NOMBRE\n' "$0" >&2
    exit 2
fi
printf 'Hola, %s\n' "$1"
```

`>&2` envía el mensaje al canal de errores. `exit 2` termina el script con
un código distinto de cero, que normalmente indica un problema.

Para pedir un dato durante la ejecución:

```bash
read -r -p '¿Cómo te llamas? ' nombre
printf 'Hola, %s\n' "$nombre"
```

`-r` evita que `read` interprete las barras invertidas como escapes.

**Práctica:** recibe dos nombres como argumentos y salúdalos. Si falta uno,
muestra cómo se usa el script.

## 5. Condiciones

`if` ejecuta un bloque según una condición. `[[ ... ]]` es la forma
recomendada de Bash para comprobar condiciones:

```bash
if [[ -f "$ruta" ]]; then
    printf 'Es un archivo normal\n'
elif [[ -d "$ruta" ]]; then
    printf 'Es una carpeta\n'
else
    printf 'No existe como archivo o carpeta\n'
fi
```

Pruebas frecuentes de rutas: `-e` existe, `-f` es archivo normal, `-d` es
directorio, `-r` se puede leer y `-w` se puede escribir. Para comprobar si
un texto está vacío, usa `[[ -z "$texto" ]]`.

Para comparar texto usa `==` o `!=`. Para números usa `-eq` (igual), `-ne`
(distinto), `-lt` (menor), `-le` (menor o igual), `-gt` (mayor) y `-ge`
(mayor o igual):

```bash
if [[ "$respuesta" == "sí" ]]; then
    printf 'De acuerdo\n'
fi
if [[ "$edad" -ge 18 ]]; then
    printf 'La edad es 18 o más\n'
fi
```

**Práctica:** pide una ruta y muestra si es un archivo, una carpeta o si no
existe.

## 6. Bucles

`for` recorre una lista de valores:

```bash
for color in rojo verde azul; do
    printf 'Color: %s\n' "$color"
done
```

Para recorrer argumentos sin dividir los que contienen espacios, usa `"$@"`:

```bash
for argumento in "$@"; do
    printf 'Argumento: %s\n' "$argumento"
done
```

`while` repite las instrucciones mientras la condición tenga éxito:

```bash
contador=1
while [[ "$contador" -le 3 ]]; do
    printf '%s\n' "$contador"
    ((contador += 1))
done
```

`((...))` permite hacer operaciones aritméticas. La forma `((contador += 1))`
incrementa el valor.

**Práctica:** recorre los argumentos del script. Pruébalo con un argumento
que contenga espacios, escrito entre comillas.

## 7. Funciones

Las funciones agrupan instrucciones reutilizables:

```bash
saludar() {
    local nombre="$1"
    printf 'Hola, %s\n' "$nombre"
}

saludar 'Ada Lovelace'
```

`local` limita la variable a la función. `return` comunica un código de
salida entre 0 y 255; no devuelve texto. Para producir texto, usa `printf`
y captura la salida:

```bash
crear_saludo() {
    printf 'Hola, %s\n' "$1"
}

saludo="$(crear_saludo 'Ada')"
printf '%s\n' "$saludo"
```

`$(...)` ejecuta un comando y sustituye la expresión por su salida.

**Práctica:** crea una función que reciba una ruta e informe si existe.

## 8. Códigos de salida, tuberías y redirecciones

Los comandos terminan con un código: `0` suele indicar éxito y otro valor,
un problema. `if` puede comprobar el resultado directamente. También se
puede consultar `$?` inmediatamente después del comando:

```bash
mkdir carpeta-prueba
codigo=$?
printf 'Código de salida: %s\n' "$codigo"
```

La tubería `|` conecta la salida de un comando con la entrada del siguiente:

```bash
printf 'rojo\nverde\nazul\n' | sort
```

Redirecciones habituales:

| Operador | Efecto |
| --- | --- |
| `>` | Escribe la salida y reemplaza el contenido del destino. |
| `>>` | Añade la salida al final del archivo destino. |
| `<` | Lee la entrada desde un archivo. |
| `2>` | Escribe los errores en un archivo. |
| `2>&1` | Envía los errores al mismo destino que la salida normal. |

**Atención:** `>` puede reemplazar un archivo existente. Practica con
archivos nuevos dentro de tu carpeta de ejercicios.

```bash
printf 'uno\ndos\ntres\n' > ejemplo.txt
wc ejemplo.txt
```

## 9. Símbolos básicos

| Símbolo | Para qué sirve | Ejemplo |
| --- | --- | --- |
| `#` | Comentario; al inicio también puede declarar el intérprete (`#!`). | `# nota` |
| `$` | Expandir una variable o parámetro. | `"$nombre"`, `$1` |
| `${...}` | Delimitar una variable. | `${nombre}` |
| `"..."` | Permitir expansiones y conservar espacios. | `"$ruta"` |
| `'...'` | Mantener el texto literalmente. | `'$nombre'` |
| `;` | Separar comandos en una misma línea. | `pwd; date` |
| `&&` | Ejecutar el segundo comando solo si el primero tuvo éxito. | `mkdir nueva && cd nueva` |
| `\|\|` | Ejecutar el segundo comando solo si el primero falló. | `comprobar \|\| printf 'Falló\n'` |
| `\|` | Pasar la salida de un comando al siguiente. | `printf 'b\\na\\n' \| sort` |
| `>` / `>>` | Reemplazar archivo destino o añadir al final. | `printf 'hola\n' > salida.txt` |
| `$(...)` | Capturar la salida de un comando. | `hoy="$(date +%F)"` |
| `[[ ... ]]` | Evaluar una condición de Bash. | `[[ -f "$ruta" ]]` |
| `(( ... ))` | Evaluar una operación aritmética. | `((contador += 1))` |

`&&` y `||` conectan comandos. Un `&` al final puede lanzar un proceso en
segundo plano; `|` crea una tubería.

## 10. Errores y buenas prácticas

En scripts propios se suele usar esta configuración:

```bash
#!/usr/bin/env bash
set -o errexit
set -o nounset
set -o pipefail
```

Estas opciones detienen algunos scripts ante errores, avisan sobre variables
sin definir y permiten que una tubería falle si falla uno de sus comandos.
No reemplazan la validación. `errexit` tiene excepciones; usa `if` para
gestionar los fallos esperados explícitamente.

- Cita las variables: `"$ruta"` y `"$@"`.
- Comprueba argumentos y entradas antes de usarlos.
- Usa nombres descriptivos y `local` en funciones.
- Envía errores y mensajes de uso a `stderr` con `>&2`.
- No uses `eval` con datos de usuario; puede ejecutar texto como código.
- Prueba con rutas inexistentes y nombres que incluyan espacios.
- Revisa los scripts con ShellCheck cuando esté disponible.

Para comprobar la sintaxis sin ejecutar y para ver una traza:

```bash
bash -n mi_script.sh
bash -x ./mi_script.sh argumento
```

La traza muestra los comandos expandidos. Evítala si pudiera mostrar datos
privados.

## 11. Proyecto final: informe de archivos

Escribe `informe.sh`, que reciba una carpeta y resuma sus archivos sin
modificarlos. Avanza por etapas:

1. Comprueba que se recibió exactamente una ruta.
2. Comprueba que la ruta existe y es una carpeta (`[[ -d "$ruta" ]]`).
3. Recorre las entradas sin perder los espacios en los nombres. Investiga
   `nullglob` y qué sucede si la carpeta está vacía.
4. Cuenta los archivos normales e imprime sus nombres con `printf`.
5. Añade el tamaño de cada archivo con una herramienta como `wc -c` o
   `stat`.
6. Escribe errores en `stderr` y devuelve un código distinto de cero si la
   entrada no es válida.
7. Prueba una carpeta vacía, una ruta inexistente, una ruta con espacios y
   un archivo cuyo nombre tenga espacios.

**Criterios para terminar:** no modifica los archivos, maneja entradas
inválidas y funciona con nombres que contienen espacios.

## 12. Chuleta y recursos

```bash
bash --version       # versión de Bash
bash script.sh       # ejecutar con Bash
chmod +x script.sh   # dar permiso de ejecución
./script.sh          # ejecutar desde la carpeta actual
bash -n script.sh    # comprobar sintaxis
bash -x script.sh    # mostrar la traza al ejecutar
```

Recursos para continuar:

- [Manual de GNU Bash](https://www.gnu.org/software/bash/manual/)
- [ShellCheck](https://www.shellcheck.net/) para revisar scripts.

Antes de usar un script para modificar archivos importantes, pruébalo con
datos de práctica y confirma qué archivos tocará.
