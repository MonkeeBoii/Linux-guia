# Guía inicial de Linux

**Objetivo:** entender qué es Linux, conocer las partes principales de un
sistema Linux y aprender a empezar a usarlo desde el escritorio y la
terminal. No hace falta experiencia previa.

## Índice

1. [¿Qué es Linux?](#1-qué-es-linux)
2. [¿De qué se compone un sistema Linux?](#2-de-qué-se-compone-un-sistema-linux)
3. [Entorno gráfico y escritorio](#3-entorno-gráfico-y-escritorio)
4. [Distribuciones](#4-distribuciones)
5. [Primeros pasos con la terminal](#5-primeros-pasos-con-la-terminal)
6. [Comandos y símbolos por sistema](#6-comandos-y-símbolos-por-sistema)
7. [Instalar programas y actualizar el sistema](#7-instalar-programas-y-actualizar-el-sistema)
8. [Utilidades útiles al empezar](#8-utilidades-útiles-al-empezar)
9. [Glosario](#9-glosario)

---

## 1. ¿Qué es Linux?

Linux es, en sentido estricto, el **núcleo** (*kernel*, en inglés) de un
sistema operativo. El núcleo es la parte central que coordina el procesador,
la memoria, los discos, la red y otros dispositivos, y permite que los
programas se comuniquen con ellos. Se puede imaginar como el encargado de
repartir el trabajo entre los programas y las piezas del ordenador.

En el uso cotidiano, cuando alguien dice «Linux», normalmente se refiere a un
sistema operativo completo construido alrededor del núcleo Linux. Incluye
herramientas, bibliotecas, programas y, a menudo, un escritorio gráfico.

Linux es software libre y de código abierto: se puede estudiar, modificar y
redistribuir según las licencias de cada componente. **Código abierto** quiere
decir que el código que forma el programa está disponible para que otras
personas lo revisen y, según su licencia, lo modifiquen o compartan. Lo
mantienen personas,
comunidades y empresas. Se usa en ordenadores personales, servidores,
superordenadores, dispositivos integrados y muchos otros sistemas.

Linux no es una única edición idéntica para todo el mundo. Hay distintas
**distribuciones** que reúnen componentes y programas diferentes; se explican
más adelante.

## 2. ¿De qué se compone un sistema Linux?

Un sistema Linux reúne varias capas. No es necesario aprenderlas de memoria;
este esquema ayuda a entender qué hace cada una:

| Parte | Para qué sirve | Ejemplos |
| --- | --- | --- |
| Hardware | Componentes físicos del equipo | Procesador, memoria, pantalla, disco |
| Núcleo (*kernel*) | Comunica los programas con el hardware y reparte recursos | Linux |
| Controladores (*drivers*) | Ayudan al núcleo a manejar dispositivos; son instrucciones específicas para cada pieza | Gráficos, Wi-Fi, sonido |
| Bibliotecas y servicios | Funciones que reutilizan programas y tareas que funcionan en segundo plano | Audio, red, inicio de sesión |
| Shell (intérprete de órdenes) | Lee e interpreta las órdenes escritas en la terminal | Bash, Zsh |
| Entorno de escritorio | Muestra ventanas, paneles, menús y ajustes | GNOME, KDE Plasma, Xfce |
| Aplicaciones | Programas que usa la persona | Navegador, editor, reproductor |

Al encender el equipo, un **cargador de arranque** (programa que prepara el
inicio del sistema) inicia el núcleo. Después se ponen en marcha **servicios**
(tareas que siguen funcionando sin que tengas que abrirlas cada vez) y aparece
la pantalla de inicio de sesión. A partir de ahí se puede usar un escritorio
gráfico, una terminal o ambos.

## 3. Entorno gráfico y escritorio

Un **entorno gráfico** (también llamado interfaz gráfica) permite manejar el ordenador con elementos visuales:
ventanas, iconos, menús, botones y un puntero. El **entorno de escritorio** es
el conjunto que ofrece esa experiencia; suele incluir el panel o menú de
aplicaciones, el **gestor de ventanas** (la parte que organiza cómo se colocan
y muestran las ventanas), ajustes y algunas aplicaciones básicas.

Algunos entornos conocidos son:

- **GNOME:** diseño sencillo y orientado a las actividades.
- **KDE Plasma:** muchas opciones de personalización.
- **Xfce:** ligero y tradicional.
- **Cinnamon:** escritorio familiar para quienes vienen de otros sistemas.

El entorno gráfico no es Linux entero: es una parte que funciona sobre el
sistema. También se puede usar Linux sin escritorio, algo habitual en
servidores. La **terminal** es otra forma de dar instrucciones; puede abrirse
como una aplicación dentro del escritorio.

## 4. Distribuciones

Una **distribución** (o *distro*, forma abreviada de decir distribución)
combina el núcleo Linux con un método de
instalación, programas, actualizaciones, herramientas de administración y
opciones de escritorio. Las distribuciones suelen ofrecer repositorios:
catálogos de programas preparados para esa distribución, que se pueden
instalar desde una aplicación
gráfica o desde la terminal.

Algunos ejemplos conocidos:

| Distribución | Enfoque general |
| --- | --- |
| Ubuntu | Uso general, documentación amplia y versiones con soporte prolongado |
| Linux Mint | Escritorio familiar y sencillo para empezar |
| Fedora | Tecnologías recientes y herramientas de software libre |
| Debian | Estabilidad y amplia selección de paquetes |
| Arch Linux | Distribución flexible, con instalación y configuración que suelen requerir más trabajo manual |

No existe una distribución mejor para todas las personas. Para empezar,
conviene elegir una con documentación clara y probarla primero en un equipo
secundario o una máquina virtual. Antes de instalarla en un ordenador, guarda
una copia de los archivos importantes y sigue las instrucciones oficiales de
esa distribución. Arch Linux ofrece un sistema muy configurable y su
documentación es útil, pero normalmente requiere más participación al instalar
y mantenerlo. No es necesario elegir Arch para aprender los fundamentos de
Linux.

## 5. Primeros pasos con la terminal

La terminal es una ventana donde se escriben órdenes. Una orden puede tener
un **comando** (el programa que realiza la tarea), **opciones** (que cambian
cómo trabaja) y **argumentos** (los datos sobre los que trabaja). La tabla
reúne ejemplos de los tres.

Cada usuario tiene una carpeta personal, normalmente `/home/tu_usuario`. El
símbolo `~` representa esa carpeta. Linux distingue mayúsculas de
minúsculas: `Notas.txt` y `notas.txt` son nombres distintos.

## 6. Comandos y símbolos por sistema

Las tablas separan los comandos de uso general, los comandos para instalar
programas según la distribución y los símbolos de la terminal. `archivo`,
`carpeta` y `nombre-del-paquete` son ejemplos que debes sustituir por nombres
reales. Practica en una carpeta de pruebas y revisa las rutas antes de cambiar
o borrar archivos.

### Comandos generales

| Comando | Para qué sirve | Cómo se usa |
| --- | --- | --- |
| `pwd` | Muestra la carpeta actual | `pwd` |
| `whoami` | Muestra tu nombre de usuario | `whoami` |
| `ls` | Lista archivos y carpetas; `-l` muestra detalles y `-a` incluye los ocultos | `ls -la` o `ls -l Documentos` |
| `cd carpeta` | Entra en una carpeta | `cd Documentos` |
| `mkdir carpeta` | Crea una carpeta; `-p` también crea las carpetas superiores que falten | `mkdir -p ~/practicas-linux` |
| `touch archivo` | Crea un archivo vacío si aún no existe | `touch notas.txt` |
| `cp origen destino` | Copia archivos; para carpetas se suele añadir la opción `-r` | `cp notas.txt copia.txt` |
| `mv origen destino` | Mueve un archivo o cambia su nombre | `mv copia.txt respaldo.txt` |
| `rm archivo` | Borra un archivo; normalmente no lo manda a la papelera | `rm copia.txt` |
| `cat archivo` | Muestra el contenido de un archivo de texto | `cat notas.txt` |
| `less archivo` | Lee un archivo por páginas; pulsa `q` para salir | `less notas.txt` |
| `head archivo` / `tail archivo` | Muestra el principio o el final de un archivo | `head notas.txt` |
| `printf texto` | Imprime texto con formato | `printf 'Hola\n'` |
| `clear` | Limpia la vista de la terminal | `clear` |
| `man comando` | Abre el manual completo; pulsa `q` para salir | `man ls` |
| `comando --help` | Muestra ayuda breve, si el comando la ofrece | `cp --help` |
| `tldr comando` | Muestra ejemplos cortos de uso; es una guía comunitaria complementaria | `tldr tar` |
| `grep texto archivo` | Busca texto dentro de un archivo | `grep "Linux" notas.txt` |
| `find ruta -name patrón` | Busca archivos por nombre; las comillas dejan que `find` interprete el patrón | `find ~/Documentos -name "*.txt"` |
| `df -h` | Muestra el espacio usado y libre en discos; `-h` usa unidades fáciles de leer | `df -h` |
| `free -h` | Muestra el uso de memoria | `free -h` |
| `uname -a` | Muestra información del núcleo y del equipo | `uname -a` |
| `ip addr` | Muestra información de las conexiones de red | `ip addr` |
| `ps` | Muestra procesos, es decir, programas que están ejecutándose | `ps` |
| `history` | Muestra órdenes usadas recientemente | `history` |
| `curl` / `wget` | Descargan datos de Internet y pueden guardarlos en un archivo | `curl -o pagina.html https://example.com` o `wget -O pagina.html https://example.com` |
| `git` | Herramienta para guardar y consultar cambios en archivos de proyectos | `git --version` comprueba si está instalado |

### Instalar y actualizar según la distribución

Estos comandos cambian el sistema y pueden pedir la contraseña de
administración. En Arch, no interrumpas una actualización a mitad. En Debian,
Ubuntu y Mint, ejecuta primero la actualización de la lista y después la
actualización de programas.

**Debian, Ubuntu y Linux Mint (APT)**

| Comando | Para qué sirve |
| --- | --- |
| `sudo apt update` | Actualiza la lista de programas disponibles |
| `sudo apt upgrade` | Actualiza los programas instalados |
| `sudo apt install nombre-del-paquete` | Instala un programa |

**Fedora (DNF)**

| Comando | Para qué sirve |
| --- | --- |
| `sudo dnf upgrade` | Actualiza los programas instalados |
| `sudo dnf install nombre-del-paquete` | Instala un programa |

**Arch Linux (`pacman`)**

| Comando | Para qué sirve |
| --- | --- |
| `sudo pacman -Syu` | Sincroniza la información de paquetes y actualiza el sistema |
| `sudo pacman -S nombre-del-paquete` | Instala un programa |
| `sudo pacman -S tldr` | Instala el cliente de ejemplos `tldr` |

En cualquier distribución, `sudo comando` ejecuta la orden con permisos de
administración. Úsalo solo cuando entiendas qué hace la orden.

### Símbolos, opciones y atajos (no son comandos)

| Símbolo u opción | Qué significa | Ejemplo |
| --- | --- | --- |
| `~` | Tu carpeta personal | `cd ~/Documentos` |
| `/` | Separa nombres de carpetas; al principio indica una ruta absoluta | `/home/ana/Documentos` |
| `.` / `..` | La carpeta actual / la carpeta superior | `cd ..` |
| `*` | Sustituye cualquier cantidad de caracteres en un patrón de nombres | `ls *.txt` lista los archivos `.txt` |
| `?` | Sustituye un carácter en un patrón de nombres | `ls foto?.jpg` puede encontrar `foto1.jpg` |
| `>` | Envía la salida de un comando a un archivo y reemplaza lo que hubiera | `printf 'Hola\n' > saludo.txt` |
| `>>` | Envía la salida al final de un archivo sin borrar lo anterior | `printf 'Otra línea\n' >> saludo.txt` |
| `|` | Pasa la salida de un comando como entrada del siguiente (tubería) | `ls | grep ".txt"` |
| `"texto"` | Mantiene los espacios como parte del mismo argumento y permite interpretar variables | `grep "Linux Mint" notas.txt` |
| `'texto'` | Mantiene el texto literal; las variables no se expanden | `printf '%s\n' '$HOME'` |
| `$variable` | Representa el valor de una variable del entorno o de la shell | `printf '%s\n' "$HOME"` muestra la ruta de tu carpeta personal |
| `-r`, `-l`, `-a`, `-h`, `-p`, `-S`, `-y`, `-u` | Son opciones; su significado depende del comando. En Arch, `-S`, `-y` y `-u` se usan para sincronizar y actualizar paquetes | `mkdir -p practicas` o `pacman -Syu` |
| **Tab** | Completa nombres de archivos y carpetas en muchas terminales | Escribe unas letras y pulsa **Tab** |

Los patrones `*` y `?` suelen expandirse por la shell antes de ejecutar el
comando. Entre comillas, normalmente se tratan como texto literal. `>` puede
borrar el contenido anterior del archivo indicado, así que comprueba bien el
nombre y la ruta. Al escribir la contraseña de administración quizá no
aparezcan caracteres en pantalla.

## 7. Instalar programas y actualizar el sistema

La mayoría de las distribuciones incluye una tienda gráfica de programas.
Puedes usar las tablas anteriores para consultar comandos generales y los
comandos de instalación de cada distribución. Prefiere la tienda gráfica o
los repositorios oficiales y consulta la documentación de tu distribución.

## 8. Utilidades útiles al empezar

No hace falta instalar muchas cosas de inmediato. Comprueba primero lo que
ya incluye tu sistema. Estas utilidades suelen ser útiles:

- **Gestor de archivos:** explorar carpetas, copiar archivos y usar la
  papelera.
- **Navegador web:** acceder a sitios y documentación.
- **Terminal:** practicar comandos y consultar el estado del sistema.
- **Editor de texto:** crear apuntes o editar archivos de configuración; al
  principio usa uno gráfico sencillo.
- **Gestor de software:** instalar y quitar aplicaciones desde la interfaz.
- **Copias de seguridad:** conservar una copia de documentos importantes en
  otro disco o servicio de confianza.
- **Herramienta de actualización:** instalar correcciones y versiones nuevas
  desde los repositorios configurados.
- **`curl` o `wget`:** descargar datos desde la web cuando una guía lo pida;
  no ejecutes automáticamente lo que descargues sin entenderlo.

Según lo que quieras hacer más adelante, podrías aprender Git para proyectos,
un editor de código para programar o herramientas multimedia. Puedes
añadirlas cuando las necesites, siempre desde una fuente fiable.

## 9. Glosario

- **Núcleo o kernel:** parte central que administra recursos y comunica el
  software con el hardware. *Kernel* es la palabra inglesa que suele usarse
  para «núcleo».
- **Distribución:** sistema Linux preparado para instalar y usar, con
  herramientas y programas seleccionados.
- **Entorno de escritorio:** componentes visuales que ofrecen ventanas,
  paneles, menús y ajustes.
- **Terminal:** aplicación para escribir órdenes.
- **Shell:** programa que interpreta las órdenes escritas en la terminal; es
  como el traductor entre lo que escribes y el sistema.
- **Repositorio:** catálogo en línea de programas preparado y mantenido para
  una distribución.
- **Paquete:** archivo preparado con un programa y las instrucciones que el
  sistema necesita para instalarlo.
- **Permisos:** reglas que indican quién puede leer, modificar o ejecutar un
  archivo.
- **Hardware:** las partes físicas del ordenador, como la memoria o el disco.
- **Controlador o driver:** programa que ayuda al sistema a comunicarse con un
  dispositivo concreto.
- **Redirección:** enviar el resultado de un comando a un archivo u otro
  destino, en vez de mostrarlo en pantalla.
- **Proceso:** programa que está ejecutándose en ese momento.
