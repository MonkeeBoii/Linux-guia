# Guía práctica de Docker: de los fundamentos a proyectos reales

**Objetivo:** aprender a crear imágenes, escribir Dockerfiles, orquestar
servicios con Docker Compose y administrar contenedores con criterios de
seguridad y mantenimiento.

**Enfoque:** aprender haciendo. Cada módulo incluye conceptos, comandos
o archivos de ejemplo y un proyecto breve que reutiliza lo aprendido.

> Los ejemplos están pensados para Linux. En Windows se pueden adaptar
> usando Docker Desktop y una terminal compatible. Ejecuta los comandos
> desde la carpeta indicada en cada ejercicio.

## Recomendaciones para estudiar

1.  No avances de módulo hasta poder explicar con tus palabras qué hace
    cada instrucción.
2.  Escribe los Dockerfiles y YAML manualmente al menos una vez.
3.  Antes de borrar un volumen, comprueba qué datos contiene.
4.  Conserva los proyectos en un repositorio Git, pero excluye secretos
    y datos persistentes.
5.  Cuando aparezca un error, consulta primero `docker ps -a`,
    `docker logs` e `docker inspect`.
6.  Repite los proyectos cambiando nombres, puertos, variables y
    servicios.

**Meta final:** ser capaz de diseñar, construir, ejecutar, conectar,
mantener y diagnosticar una infraestructura basada en Docker sin
depender de archivos de ejemplo que no comprendas.

------------------------------------------------------------------------

## Índice

1.  [Preparar el entorno](#1-preparar-el-entorno)
2.  [Repaso operativo de Docker](#2-repaso-operativo-de-docker)
3.  [Crear imágenes con Dockerfile](#3-crear-imágenes-con-dockerfile)
4.  [Variables, configuración y
    ejecución](#4-variables-configuración-y-ejecución)
5.  [Persistencia: volúmenes y bind
    mounts](#5-persistencia-volúmenes-y-bind-mounts)
6.  [Redes y comunicación entre
    contenedores](#6-redes-y-comunicación-entre-contenedores)
7.  [Docker Compose](#7-docker-compose)
8.  [Proyecto integrado: web, PHP y
    MariaDB](#8-proyecto-integrado-web-php-y-mariadb)
9.  [Construcciones avanzadas y
    optimización](#9-construcciones-avanzadas-y-optimización)
10. [Seguridad y buenas prácticas](#10-seguridad-y-buenas-prácticas)
11. [Administración, diagnóstico y
    mantenimiento](#11-administración-diagnóstico-y-mantenimiento)
12. [Proyecto final: pequeña
    infraestructura](#12-proyecto-final-pequeña-infraestructura)
13. [Chuleta de comandos](#13-chuleta-de-comandos)
14. [Glosario](#14-glosario)

------------------------------------------------------------------------

## 1. Preparar el entorno

### Qué necesitas

-   Una distribución Linux, preferiblemente Ubuntu Server o CachyOS.
-   Docker Engine.
-   El complemento Docker Compose.
-   Un usuario con permisos para ejecutar Docker.
-   Un editor de texto y una terminal.

Comprueba la instalación:

``` bash
docker --version
docker compose version
docker info
```

En sistemas basados en systemd, puedes comprobar el servicio:

``` bash
sudo systemctl status docker
sudo systemctl enable --now docker
```

En Arch Linux y derivados, Docker y Compose pueden instalarse desde los
repositorios configurados:

``` bash
sudo pacman -S docker docker-compose
```

En Ubuntu, utiliza las instrucciones oficiales de instalación de Docker
Engine para tu versión. Evita mezclar paquetes de distintas guías o
repositorios.

Para no tener que anteponer `sudo` a cada comando, Docker permite añadir
el usuario al grupo `docker`:

``` bash
sudo usermod -aG docker "$USER"
```

Cierra la sesión y vuelve a entrar para aplicar el cambio.
**Advertencia:** pertenecer al grupo `docker` concede privilegios
equivalentes a los de administrador en muchos escenarios. En equipos
compartidos o de producción, valora cuidadosamente esta opción.

Prueba Docker:

``` bash
docker run --rm hello-world
```

### Proyecto 1: comprobar el entorno

1.  Verifica las versiones de Docker y Compose.
2.  Ejecuta `hello-world`.
3.  Consulta `docker info`.
4.  Comprueba el estado del servicio.
5.  Anota cualquier error y cómo lo solucionaste.

**Resultado esperado:** Docker puede descargar una imagen, crear un
contenedor, ejecutarlo y finalizarlo.

------------------------------------------------------------------------

## 2. Repaso operativo de Docker

Antes de construir imágenes, conviene dominar el ciclo de vida de un
contenedor.

### Conceptos esenciales

-   **Imagen:** plantilla de solo lectura utilizada para crear
    contenedores.
-   **Contenedor:** instancia ejecutable de una imagen.
-   **Registro:** servicio donde se almacenan y distribuyen imágenes,
    por ejemplo Docker Hub.
-   **Volumen:** almacenamiento persistente administrado por Docker.
-   **Red:** mecanismo que permite la comunicación entre contenedores.
-   **Puerto publicado:** puerto del host conectado a un puerto del
    contenedor.

### Comandos habituales

Descargar una imagen:

``` bash
docker pull nginx:alpine
```

Listar imágenes:

``` bash
docker images
```

Crear y ejecutar un contenedor:

``` bash
docker run -d --name web-prueba -p 8080:80 nginx:alpine
```

Abrir `http://localhost:8080` en el navegador.

Ver contenedores activos:

``` bash
docker ps
```

Ver todos, incluidos los detenidos:

``` bash
docker ps -a
```

Consultar los registros:

``` bash
docker logs web-prueba
docker logs -f web-prueba
```

Abrir una terminal dentro del contenedor:

``` bash
docker exec -it web-prueba sh
```

Detener, iniciar y eliminar:

``` bash
docker stop web-prueba
docker start web-prueba
docker rm -f web-prueba
```

### Proyecto 2: servidor web temporal

1.  Descarga `nginx:alpine`.
2.  Arranca un contenedor llamado `web-prueba`.
3.  Publica el puerto 80 del contenedor en el 8080 del equipo.
4.  Comprueba la página desde el navegador.
5.  Consulta sus logs.
6.  Entra al contenedor con `docker exec`.
7.  Detén y elimina el contenedor.

**Resultado esperado:** saber gestionar un contenedor sin necesidad de
crear todavía una imagen propia.

------------------------------------------------------------------------

## 3. Crear imágenes con Dockerfile

Un `Dockerfile` es un archivo de texto con instrucciones para construir
una imagen propia. Se guarda normalmente en la raíz del proyecto.

### Instrucciones principales

  -----------------------------------------------------------------------
  Instrucción                         Función
  ----------------------------------- -----------------------------------
  `FROM`                              Selecciona la imagen base.

  `WORKDIR`                           Define el directorio de trabajo.

  `COPY`                              Copia archivos desde el contexto de
                                      construcción.

  `ADD`                               Copia archivos y admite algunas
                                      funciones adicionales; normalmente
                                      se prefiere `COPY`.

  `RUN`                               Ejecuta comandos durante la
                                      construcción.

  `ENV`                               Define variables de entorno.

  `EXPOSE`                            Documenta el puerto que usa la
                                      aplicación. No publica el puerto
                                      por sí solo.

  `CMD`                               Define el comando predeterminado
                                      del contenedor.

  `ENTRYPOINT`                        Define el ejecutable principal del
                                      contenedor.
  -----------------------------------------------------------------------

### Ejemplo: crear un Apache personalizado

Estructura:

``` text
mi-servidor/
├── Dockerfile
└── index.html
```

Archivo `Dockerfile`:

``` dockerfile
FROM ubuntu:24.04

RUN apt-get update && \
    apt-get install -y --no-install-recommends apache2 && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

COPY index.html /var/www/html/index.html

EXPOSE 80

CMD ["apachectl", "-D", "FOREGROUND"]
```

Archivo `index.html`:

``` html
<!doctype html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <title>Mi primer Dockerfile</title>
</head>
<body>
    <h1>Servidor creado con Docker</h1>
    <p>Esta página está dentro de mi imagen personalizada.</p>
</body>
</html>
```

Construye la imagen desde la carpeta `mi-servidor`:

``` bash
docker build -t mi-apache:v1 .
```

El punto final representa el **contexto de construcción**: los archivos
que Docker puede utilizar durante el build.

Ejecuta la imagen:

``` bash
docker run -d --name mi-web -p 8080:80 mi-apache:v1
```

Comprueba `http://localhost:8080`.

### Proyecto 3: personalizar una imagen

1.  Crea la estructura anterior.
2.  Escribe el Dockerfile sin copiarlo automáticamente.
3.  Construye `mi-apache:v1`.
4.  Ejecuta el contenedor en el puerto 8080.
5.  Cambia el contenido de `index.html`.
6.  Construye una versión `v2` y crea un contenedor nuevo para probarla.

**Resultado esperado:** comprender cómo se transforma un conjunto de
archivos en una imagen reutilizable.

------------------------------------------------------------------------

## 4. Variables, configuración y ejecución

No toda configuración debe quedar escrita dentro de la imagen. Es mejor
separar la imagen de los valores que pueden cambiar entre entornos.

### Variables de entorno

Docker permite pasar variables al crear el contenedor:

``` bash
docker run -d \
  --name web-config \
  -e ENTORNO=desarrollo \
  -e MENSAJE="Hola desde Docker" \
  nginx:alpine
```

Consulta las variables:

``` bash
docker exec web-config printenv
```

También puedes utilizar un archivo `.env` con Docker Compose. No guardes
contraseñas reales en repositorios Git.

### Diferencia entre `CMD` y `ENTRYPOINT`

-   `CMD` establece el comando o los argumentos predeterminados.
-   `ENTRYPOINT` establece el ejecutable principal.
-   Se pueden combinar para que `CMD` proporcione argumentos
    predeterminados a `ENTRYPOINT`.

Ejemplo sencillo:

``` dockerfile
FROM alpine:3.20
CMD ["echo", "Hola desde el contenedor"]
```

Construcción y ejecución:

``` bash
docker build -t saludo:v1 .
docker run --rm saludo:v1
docker run --rm saludo:v1 echo "Otro mensaje"
```

### Proyecto 4: contenedor configurable

Crea una pequeña imagen basada en Alpine que muestre un mensaje
configurable mediante una variable de entorno. Pruébala con dos mensajes
distintos sin reconstruir la imagen.

**Resultado esperado:** distinguir entre lo que forma parte de una
imagen y lo que se configura al ejecutar un contenedor.

------------------------------------------------------------------------

## 5. Persistencia: volúmenes y bind mounts

El sistema de archivos interno de un contenedor es efímero: si eliminas
el contenedor, los datos que solo estaban dentro de él pueden perderse.

Para conservar datos se utilizan principalmente:

-   **Volumen:** Docker gestiona su ubicación y ciclo de vida.
-   **Bind mount:** conecta una ruta concreta del host con una ruta del
    contenedor.

### Volumen administrado por Docker

``` bash
docker volume create datos-web
docker volume ls
```

Ejecuta un contenedor que use el volumen:

``` bash
docker run -d \
  --name web-volumen \
  -v datos-web:/usr/share/nginx/html \
  nginx:alpine
```

Consulta los detalles:

``` bash
docker volume inspect datos-web
```

### Bind mount

Desde la carpeta del proyecto:

``` bash
mkdir -p web
echo '<h1>Contenido del host</h1>' > web/index.html
```

Monta esa carpeta:

``` bash
docker run -d \
  --name web-bind \
  -p 8081:80 \
  --mount type=bind,source="$(pwd)/web",target=/usr/share/nginx/html,readonly \
  nginx:alpine
```

La opción `readonly` impide que el contenedor modifique el contenido
montado.

### Proyecto 5: página persistente

1.  Crea una página HTML en el host.
2.  Móntala en Nginx mediante un bind mount.
3.  Modifica el HTML desde el host y actualiza el navegador.
4.  Elimina el contenedor y créalo de nuevo con el mismo montaje.
5.  Comprueba que los archivos siguen existiendo.

**Resultado esperado:** comprender la diferencia entre el ciclo de vida
del contenedor y el de los datos.

------------------------------------------------------------------------

## 6. Redes y comunicación entre contenedores

Los contenedores pueden comunicarse mediante redes Docker. En una red
definida por el usuario, los servicios pueden localizarse por su nombre.

### Crear una red

``` bash
docker network create red-laboratorio
docker network ls
```

Ejecutar dos contenedores en la misma red:

``` bash
docker run -d \
  --name servidor \
  --network red-laboratorio \
  nginx:alpine
```

``` bash
docker run --rm \
  --network red-laboratorio \
  alpine:3.20 \
  wget -qO- http://servidor
```

El segundo contenedor utiliza el nombre `servidor` como destino. No
necesita conocer una dirección IP fija.

### Inspeccionar la red

``` bash
docker network inspect red-laboratorio
```

Eliminar la red cuando ya no tenga contenedores conectados:

``` bash
docker network rm red-laboratorio
```

### Proyecto 6: dos servicios conectados

1.  Crea una red llamada `red-laboratorio`.
2.  Ejecuta Nginx conectado a ella.
3.  Ejecuta un contenedor temporal Alpine en la misma red.
4.  Accede a Nginx utilizando su nombre de contenedor.
5.  Repite la prueba desde un contenedor que no esté conectado a esa red
    y compara el resultado.

**Resultado esperado:** entender el aislamiento de red y la resolución
de nombres entre contenedores.

------------------------------------------------------------------------

## 7. Docker Compose

Docker Compose permite describir y administrar una aplicación con varios
servicios mediante un archivo YAML, normalmente llamado `compose.yaml`.

### Estructura básica

``` yaml
services:
  web:
    image: nginx:alpine
    ports:
      - "8080:80"
```

Arranca los servicios:

``` bash
docker compose up -d
```

Lista los servicios:

``` bash
docker compose ps
```

Consulta los logs:

``` bash
docker compose logs -f
```

Detén y elimina los contenedores y la red creada por Compose:

``` bash
docker compose down
```

Para eliminar también los volúmenes declarados por Compose:

``` bash
docker compose down -v
```

**Atención:** `down -v` puede borrar datos persistentes. No lo ejecutes
sin comprobar antes qué volúmenes utiliza el proyecto.

### Conceptos de Compose

-   `services`: define los contenedores de la aplicación.
-   `image`: indica qué imagen utilizar.
-   `build`: construye una imagen desde un Dockerfile.
-   `ports`: publica puertos del host.
-   `environment`: define variables de entorno.
-   `env_file`: carga variables desde un archivo.
-   `volumes`: monta volúmenes o rutas.
-   `networks`: conecta servicios a redes.
-   `depends_on`: establece el orden de inicio, pero por sí solo no
    garantiza que una aplicación esté lista.
-   `restart`: establece una política de reinicio.
-   `healthcheck`: permite comprobar el estado de un servicio.

### Proyecto 7: dos servicios con Compose

Crea un `compose.yaml` con Nginx y un contenedor auxiliar. Conecta ambos
a una red definida por Compose y publica Nginx en el puerto 8080.

Practica `up`, `ps`, `logs`, `exec` y `down`.

**Resultado esperado:** administrar varios contenedores desde un único
archivo declarativo.

------------------------------------------------------------------------

## 8. Proyecto integrado: web, PHP y MariaDB

Este proyecto combina Dockerfile, Compose, redes, variables de entorno y
persistencia.

### Objetivo

Crear una aplicación PHP que se conecte a MariaDB. El servidor web será
accesible desde el host, mientras que la base de datos no publicará su
puerto al exterior.

### Estructura

``` text
proyecto-php/
├── compose.yaml
├── Dockerfile
├── .env
└── src/
    └── index.php
```

### Dockerfile

``` dockerfile
FROM php:8.3-apache

RUN docker-php-ext-install mysqli pdo pdo_mysql

COPY src/ /var/www/html/
```

### Archivo `src/index.php`

``` php
<?php

$host = getenv('DB_HOST') ?: 'database';
$user = getenv('DB_USER') ?: 'app';
$password = getenv('DB_PASSWORD');
$database = getenv('DB_NAME') ?: 'empresa';

$conn = new mysqli($host, $user, $password, $database);

if ($conn->connect_error) {
    http_response_code(500);
    exit('No se pudo conectar con la base de datos.');
}

echo '<h1>Aplicación PHP en Docker</h1>';
echo '<p>Conexión con MariaDB establecida.</p>';

$conn->close();
```

### Archivo `.env`

``` dotenv
MARIADB_ROOT_PASSWORD=cambia_esta_clave
MARIADB_DATABASE=empresa
MARIADB_USER=app
MARIADB_PASSWORD=cambia_esta_otra_clave
```

Este archivo es solo para el laboratorio. Utiliza valores propios y
evita subirlo al repositorio.

### Archivo `.gitignore`

``` gitignore
.env
```

### Archivo `compose.yaml`

``` yaml
services:
  web:
    build: .
    ports:
      - "8080:80"
    environment:
      DB_HOST: database
      DB_USER: ${MARIADB_USER}
      DB_PASSWORD: ${MARIADB_PASSWORD}
      DB_NAME: ${MARIADB_DATABASE}
    depends_on:
      database:
        condition: service_healthy
    networks:
      - frontend
      - backend

  database:
    image: mariadb:11
    environment:
      MARIADB_ROOT_PASSWORD: ${MARIADB_ROOT_PASSWORD}
      MARIADB_DATABASE: ${MARIADB_DATABASE}
      MARIADB_USER: ${MARIADB_USER}
      MARIADB_PASSWORD: ${MARIADB_PASSWORD}
    volumes:
      - datos_mariadb:/var/lib/mysql
    networks:
      - backend
    healthcheck:
      test: ["CMD", "healthcheck.sh", "--connect", "--innodb_initialized"]
      interval: 10s
      timeout: 5s
      retries: 10

networks:
  frontend:
  backend:

volumes:
  datos_mariadb:
```

### Arrancar el proyecto

Desde `proyecto-php`:

``` bash
docker compose up -d --build
docker compose ps
docker compose logs
```

Accede a:

``` text
http://localhost:8080
```

### Qué debes comprobar

1.  La página PHP se muestra correctamente.
2.  PHP puede resolver el servicio `database`.
3.  La aplicación se conecta a MariaDB.
4.  MariaDB no tiene un puerto publicado en el host.
5.  Los datos permanecen después de recrear los contenedores.

### Ejercicios de ampliación

-   Añade una tabla y muestra sus registros desde PHP.
-   Crea una red adicional si incorporas un servicio de administración.
-   Cambia una variable de entorno y observa qué ocurre.
-   Elimina solo el contenedor de base de datos y vuelve a crearlo:
    comprueba la persistencia.
-   Investiga cómo hacer una copia de seguridad lógica de la base de
    datos.

**Resultado esperado:** una aplicación multicontenedor funcional con
separación entre servicios y datos persistentes.

------------------------------------------------------------------------

## 9. Construcciones avanzadas y optimización

Cuando sepas construir imágenes sencillas, aprende a reducir su tamaño y
mejorar su mantenimiento.

### Multi-stage builds

Permiten utilizar una etapa para compilar o preparar una aplicación y
otra etapa más pequeña para ejecutarla.

Ejemplo conceptual para una aplicación Go:

``` dockerfile
FROM golang:1.23 AS builder
WORKDIR /app
COPY . .
RUN go build -o aplicacion .

FROM debian:bookworm-slim
WORKDIR /app
COPY --from=builder /app/aplicacion .
CMD ["./aplicacion"]
```

La imagen final no necesita incluir todas las herramientas de
compilación.

### Archivo `.dockerignore`

Evita enviar archivos innecesarios al contexto de construcción.

``` text
.git
.env
node_modules
*.log
tmp/
```

No incluyas archivos que la aplicación necesite para construirse. Revisa
las exclusiones antes de hacer un build.

### Etiquetas y versiones

Evita depender de `latest` en proyectos que necesiten reproducibilidad.
Utiliza etiquetas explícitas y, cuando sea necesario, fija versiones o
digests.

### Proyecto 9: optimizar una imagen

1.  Construye una imagen de una aplicación pequeña.
2.  Consulta su tamaño con `docker images`.
3.  Añade `.dockerignore`.
4.  Compara el contexto y el resultado.
5.  Si la aplicación lo permite, crea una versión multi-stage.
6.  Compara el tamaño y comprueba que la aplicación sigue funcionando.

**Resultado esperado:** entender cómo mejorar la reproducibilidad, el
tamaño y el mantenimiento de las imágenes.

------------------------------------------------------------------------

## 10. Seguridad y buenas prácticas

Un contenedor no debe considerarse automáticamente seguro por estar
aislado. La configuración y los privilegios importan.

### Recomendaciones

-   Utiliza imágenes oficiales o de proveedores confiables.
-   Fija versiones de imágenes.
-   Evita ejecutar procesos como `root` cuando no sea necesario.
-   No guardes contraseñas en Dockerfiles ni en repositorios.
-   No publiques puertos de bases de datos si no es necesario.
-   Evita `privileged: true` salvo que exista una necesidad justificada.
-   Mantén las imágenes actualizadas.
-   Reduce los paquetes instalados.
-   Utiliza `.dockerignore`.
-   Revisa los permisos de volúmenes y bind mounts.

### Usuario no privilegiado

Cuando la imagen y la aplicación lo permitan, define un usuario sin
privilegios:

``` dockerfile
FROM alpine:3.20

RUN addgroup -S app && adduser -S app -G app

WORKDIR /app
COPY --chown=app:app . .

USER app

CMD ["sh"]
```

### Proyecto 10: revisión de seguridad

1.  Inspecciona un contenedor y comprueba con qué usuario se ejecuta.
2.  Identifica si publica puertos innecesarios.
3.  Revisa qué carpetas del host tiene montadas.
4.  Comprueba si hay contraseñas escritas en el Dockerfile o en el
    repositorio.
5.  Corrige los problemas que encuentres.

**Resultado esperado:** saber detectar configuraciones innecesariamente
privilegiadas o expuestas.

------------------------------------------------------------------------

## 11. Administración, diagnóstico y mantenimiento

En administración de sistemas es importante saber investigar los fallos,
no solo arrancar contenedores.

### Comandos de diagnóstico

``` bash
docker ps -a
docker logs nombre-contenedor
docker inspect nombre-contenedor
docker stats
docker top nombre-contenedor
docker port nombre-contenedor
docker events
```

Para entrar en un contenedor:

``` bash
docker exec -it nombre-contenedor sh
```

Algunas imágenes incluyen Bash:

``` bash
docker exec -it nombre-contenedor bash
```

### Límites de recursos

Ejemplo de límite de memoria y CPU:

``` bash
docker run -d \
  --name limitado \
  --memory=256m \
  --cpus=0.5 \
  nginx:alpine
```

Consulta el uso:

``` bash
docker stats limitado
```

### Políticas de reinicio

Ejemplo:

``` bash
docker run -d \
  --name servicio \
  --restart unless-stopped \
  nginx:alpine
```

Políticas habituales:

-   `no`: no reiniciar automáticamente.
-   `on-failure`: reiniciar si el proceso termina con error.
-   `always`: intentar mantenerlo arrancado.
-   `unless-stopped`: reiniciar salvo que se haya detenido manualmente.

### Limpieza

``` bash
docker container prune
docker image prune
docker network prune
docker system df
```

Estos comandos pueden eliminar recursos que no estén en uso. Revisa
primero qué necesitas conservar.

### Proyecto 11: laboratorio de incidencias

Provoca y diagnostica estos problemas:

1.  Intenta publicar dos contenedores en el mismo puerto del host.
2.  Ejecuta un contenedor con una imagen inexistente.
3.  Cambia el nombre de un servicio en Compose sin actualizar la
    configuración de conexión.
4.  Detén un servicio del que depende otro.
5.  Consulta logs, estado e inspección para identificar la causa.

**Resultado esperado:** utilizar herramientas de diagnóstico para
explicar qué falla y cómo corregirlo.

------------------------------------------------------------------------

## 12. Proyecto final: pequeña infraestructura

### Objetivo

Construir una infraestructura local que integre lo aprendido.

### Servicios propuestos

-   **Nginx:** punto de entrada web.
-   **Aplicación PHP:** lógica de la aplicación.
-   **MariaDB:** almacenamiento de datos.
-   **Volumen:** persistencia de la base de datos.
-   **Redes:** separación de comunicación entre servicios.
-   **Compose:** administración del conjunto.

### Requisitos

1.  Cada servicio debe estar definido en `compose.yaml`.
2.  La aplicación debe construirse mediante un Dockerfile.
3.  La base de datos debe conservar los datos al recrear el contenedor.
4.  Solo deben publicarse los puertos necesarios.
5.  Las contraseñas no deben estar dentro del Dockerfile ni subirse al
    repositorio.
6.  Los servicios deben tener nombres claros.
7.  Debes poder consultar logs y diagnosticar un fallo.
8.  Debes documentar cómo iniciar y detener el proyecto.

### Entrega del proyecto

``` text
infraestructura/
├── compose.yaml
├── .env.example
├── .gitignore
├── README.md
├── app/
│   ├── Dockerfile
│   └── src/
└── nginx/
    └── default.conf
```

El archivo `.env.example` debe contener nombres de variables y valores
ficticios, nunca contraseñas reales.

### Criterios de evaluación

-   [ ] La infraestructura arranca con `docker compose up -d --build`.
-   [ ] Los servicios se comunican correctamente.
-   [ ] La base de datos conserva sus datos.
-   [ ] No se exponen servicios internos innecesariamente.
-   [ ] Las imágenes se construyen correctamente.
-   [ ] Los logs permiten investigar errores.
-   [ ] El README explica instalación, uso y mantenimiento.

**Resultado esperado:** una infraestructura reproducible que puedas
enseñar como proyecto de aprendizaje de administración de sistemas.

------------------------------------------------------------------------

## 13. Chuleta de comandos

| Acción                        | Comando                           |
|-------------------------------|-----------------------------------|
| Descargar imagen              | `docker pull imagen`              |
| Listar imágenes               | `docker images`                  |
| Construir imagen              | `docker build -t nombre:tag .`    |
| Ejecutar contenedor           | `docker run imagen`               |
| Ejecutar en segundo plano     | `docker run -d imagen`            |
| Publicar puerto               | `docker run -p 8080:80 imagen`    |
| Listar activos                | `docker ps`                       |
| Listar todos                  | `docker ps -a`                    |
| Ver logs                      | `docker logs contenedor`          |
| Entrar al contenedor          | `docker exec -it contenedor sh`   |
| Detener                       | `docker stop contenedor`          |
| Iniciar                       | `docker start contenedor`         |
| Eliminar contenedor           | `docker rm contenedor`            |
| Eliminar imagen               | `docker rmi imagen`               |
| Ver volúmenes                 | `docker volume ls`                |
| Ver redes                     | `docker network ls`               |
| Ver uso de recursos           | `docker stats`                    |
| Arrancar Compose              | `docker compose up -d`             |
| Construir y arrancar Compose  | `docker compose up -d --build`    |
| Ver servicios Compose         | `docker compose ps`                |
| Ver logs Compose              | `docker compose logs -f`           |
| Detener Compose               | `docker compose down`              |

------------------------------------------------------------------------

## 14. Glosario

| Término               | Definición                                          |
|-----------------------|-----------------------------------------------------|
| Imagen                | Plantilla utilizada para crear contenedores.        |
| Contenedor            | Instancia ejecutable de una imagen.                  |
| Dockerfile            | Archivo de instrucciones para construir una imagen. |
| Build                 | Proceso de construcción de una imagen.               |
| Registry              | Servicio de almacenamiento y distribución de imágenes. |
| Tag                   | Etiqueta que identifica una versión o variante de imagen. |
| Contexto de build     | Archivos disponibles para el proceso de construcción. |
| Volumen               | Almacenamiento persistente administrado por Docker.  |
| Bind mount            | Montaje de una ruta del host dentro del contenedor.  |
| Bridge                | Tipo de red que permite conectar contenedores.       |
| Compose               | Herramienta para definir y administrar aplicaciones multicontenedor. |
| Healthcheck           | Comprobación del estado de un servicio.              |
| Multi-stage build     | Construcción con varias etapas para separar compilación y ejecución. |
| Reverse proxy         | Servidor que recibe peticiones y las dirige a otros servicios. |
