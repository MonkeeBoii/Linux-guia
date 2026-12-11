# Guía informativa de SQL para bases de datos relacionales

Esta guía está enfocada en **bases de datos relacionales**: sistemas que
organizan la información en tablas y relacionan sus filas mediante claves.
Presenta las principales áreas de SQL con ejemplos y sirve como referencia
para entender sus conceptos. No pretende cubrir en profundidad bases de datos
no relacionales (NoSQL), aunque algunos de esos sistemas también ofrecen
lenguajes de consulta parecidos a SQL.

SQL y sus extensiones son muy amplios; este documento cubre los temas centrales
y señala dónde varía cada sistema gestor.

La guía usa SQL común a varios sistemas de bases de datos. Algunos detalles
cambian entre PostgreSQL, MySQL/MariaDB, SQLite y SQL Server; cuando una
instrucción depende del motor se indica. Los ejemplos se centran en una base
de datos de una tienda pequeña.

## Índice

1. [Qué es SQL y una base de datos relacional](#1-qué-es-sql-y-una-base-de-datos-relacional)
2. [Tablas, filas, columnas y tipos](#2-tablas-filas-columnas-y-tipos)
3. [Consultar datos con SELECT](#3-consultar-datos-con-select)
4. [Filtrar y ordenar resultados](#4-filtrar-y-ordenar-resultados)
5. [Insertar, actualizar y borrar](#5-insertar-actualizar-y-borrar)
6. [Diseñar tablas y relacionarlas](#6-diseñar-tablas-y-relacionarlas)
7. [Funciones y agrupaciones](#7-funciones-y-agrupaciones)
8. [JOIN: consultar varias tablas](#8-join-consultar-varias-tablas)
9. [Subconsultas y CTE](#9-subconsultas-y-cte)
10. [Vistas, índices y transacciones](#10-vistas-índices-y-transacciones)
11. [NULL, errores comunes y buenas prácticas](#11-null-errores-comunes-y-buenas-prácticas)
12. [Seguridad, automatización y administración](#12-seguridad-automatización-y-administración)
13. [Ejemplo integrado: resumen de ventas](#13-ejemplo-integrado-resumen-de-ventas)
14. [Áreas relacionadas y glosario](#14-áreas-relacionadas-y-glosario)

---

## 1. Qué es SQL y una base de datos relacional

**SQL** (*Structured Query Language*, lenguaje de consulta estructurada) es
un lenguaje para crear estructuras de datos y leer o modificar los datos que
contienen. Se usa con sistemas gestores de bases de datos como PostgreSQL,
MySQL/MariaDB, SQLite y SQL Server.

Una base de datos relacional organiza la información en **tablas** y conecta
unas tablas con otras. Por ejemplo, una tienda puede guardar clientes en una
tabla y pedidos en otra. El pedido guarda el identificador de su cliente para
indicar quién lo hizo.

El estándar SQL sirve de base común, pero cada sistema tiene extensiones y
diferencias. Por eso una consulta sencilla suele funcionar en varios motores,
mientras que tipos de fecha, generación de identificadores y algunas funciones
pueden variar.

### Familias de instrucciones SQL

Las instrucciones suelen agruparse por la tarea que realizan. La clasificación
exacta varía entre referencias y sistemas, pero estas categorías ayudan a
ubicar sus funciones:

| Familia | Nombre habitual | Para qué sirve | Instrucciones representativas |
| --- | --- | --- | --- |
| DQL | Lenguaje de consulta de datos | Leer datos | `SELECT` |
| DML | Lenguaje de manipulación de datos | Insertar, cambiar y borrar filas | `INSERT`, `UPDATE`, `DELETE`, `MERGE` |
| DDL | Lenguaje de definición de datos | Crear y modificar objetos de la base de datos | `CREATE`, `ALTER`, `DROP`, `TRUNCATE` |
| DCL | Lenguaje de control de datos | Administrar privilegios de acceso | `GRANT`, `REVOKE` |
| TCL | Lenguaje de control de transacciones | Confirmar o revertir cambios | `COMMIT`, `ROLLBACK`, `SAVEPOINT` |

Algunos sistemas no usan estas etiquetas de forma idéntica y pueden ofrecer
comandos adicionales.

## 2. Tablas, filas, columnas y tipos

- Una **tabla** organiza datos de un mismo tipo, como clientes.
- Una **fila** (o registro) representa un elemento concreto, como un cliente.
- Una **columna** (o campo) guarda una característica, como el correo.
- Un **tipo de dato** limita qué clase de valor se guarda: texto, número,
  fecha, verdadero/falso, entre otros.
- Una **clave primaria** identifica cada fila de forma única.
- Una **clave foránea** enlaza una fila con otra tabla.

Tipos habituales —con nombres que pueden variar por motor—:

| Tipo | Uso habitual | Ejemplo |
| --- | --- | --- |
| `INTEGER` | Números enteros | `cantidad` |
| `DECIMAL(10, 2)` | Valores decimales exactos, como dinero | `precio` |
| `VARCHAR(100)` | Texto de longitud limitada | `nombre` |
| `TEXT` | Texto más largo | `descripcion` |
| `DATE` | Una fecha | `fecha_pedido` |
| `TIME` / `TIMESTAMP` | Una hora / fecha y hora | `hora_inicio`, `creado_en` |
| `BOOLEAN` | Verdadero o falso, si el motor lo admite | `activo` |
| `BINARY` / `BLOB` | Datos binarios, como bytes de un archivo | `contenido` |
| `JSON` | Datos estructurados en formato JSON, cuando el motor lo admite | `metadatos` |
| `UUID` | Identificador universal, disponible según el motor | `public_id` |

Para importes monetarios suele convenir `DECIMAL` en lugar de `FLOAT`, porque
los números de coma flotante pueden producir pequeños errores de redondeo.
También existen tipos específicos para intervalos, enumeraciones, arreglos y
datos espaciales, aunque su disponibilidad y sintaxis dependen del motor.

## 3. Consultar datos con SELECT

`SELECT` lee datos. Indica qué columnas quieres y de qué tabla:

```sql
SELECT nombre, correo
FROM clientes;
```

Para pedir todas las columnas existe `*`, útil al explorar una tabla:

```sql
SELECT *
FROM clientes;
```

En consultas de trabajo, es mejor nombrar las columnas que necesitas. Hace
más claro el resultado y evita traer información innecesaria.

Puedes crear una expresión en el resultado y darle un alias con `AS`:

```sql
SELECT nombre, precio * 1.21 AS precio_con_impuesto
FROM productos;
```

`AS` da un nombre temporal a una columna del resultado; no cambia la tabla.

El orden de escritura habitual de una consulta es `SELECT`, `FROM`, `JOIN`,
`WHERE`, `GROUP BY`, `HAVING`, `ORDER BY` y el limitador de filas. No todas
las partes son obligatorias. Una línea que comienza con `--` es un comentario
en muchos motores y no se ejecuta.

## 4. Filtrar y ordenar resultados

`WHERE` conserva solo las filas que cumplen una condición. `ORDER BY` ordena
el resultado. `LIMIT` limita cuántas filas se muestran, aunque su sintaxis
puede variar entre motores.

```sql
SELECT nombre, precio
FROM productos
WHERE precio >= 10
ORDER BY precio DESC
LIMIT 5;
```

Operadores frecuentes:

| Operador | Significado | Ejemplo |
| --- | --- | --- |
| `=` / `<>` | Igual / distinto | `estado <> 'cancelado'` |
| `>` / `<` | Mayor / menor | `precio > 20` |
| `>=` / `<=` | Mayor o igual / menor o igual | `cantidad >= 2` |
| `AND` / `OR` | Deben cumplirse ambas condiciones / basta una | `activo = TRUE AND precio < 50` |
| `NOT` | Niega una condición | `NOT (estado = 'cancelado')` |
| `IN (...)` | Coincide con algún valor de una lista | `estado IN ('nuevo', 'enviado')` |
| `BETWEEN ... AND ...` | Está dentro de un rango, incluidos los extremos | `precio BETWEEN 5 AND 20` |
| `LIKE` | Busca un patrón de texto; `%` representa cualquier secuencia y `_` un carácter | `nombre LIKE 'A%'` |

Usa paréntesis cuando mezcles `AND` y `OR` para dejar claro el orden:

```sql
SELECT nombre, precio
FROM productos
WHERE activo = TRUE
  AND (categoria = 'libros' OR categoria = 'juegos');
```

Para quitar filas repetidas del resultado, usa `DISTINCT`:

```sql
SELECT DISTINCT categoria
FROM productos;
```

## 5. Insertar, actualizar y borrar

`INSERT` añade filas. Especificar las columnas evita depender del orden
interno de la tabla:

```sql
INSERT INTO clientes (cliente_id, nombre, correo)
VALUES (1, 'Lucía Pérez', 'lucia@example.test');
```

`UPDATE` modifica filas. El filtro `WHERE` es esencial: si se omite, se
actualizan todas las filas.

```sql
UPDATE productos
SET precio = 12.50
WHERE producto_id = 3;
```

`DELETE` borra filas. Sin `WHERE`, borra todas las filas de la tabla:

```sql
DELETE FROM clientes
WHERE cliente_id = 8;
```

Antes de una modificación o borrado, es habitual comprobar el filtro con una consulta:

```sql
SELECT * FROM productos WHERE producto_id = 3;
```

## 6. Diseñar tablas y relacionarlas

`CREATE TABLE` define una tabla. Las **restricciones** (*constraints*) hacen
que la base de datos compruebe reglas, por ejemplo que un correo no se repita
o que un precio no sea negativo.

```sql
CREATE TABLE clientes (
    cliente_id INTEGER PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(30),
    correo VARCHAR(200) UNIQUE NOT NULL
);

CREATE TABLE productos (
    producto_id INTEGER PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    categoria VARCHAR(80) NOT NULL,
    precio DECIMAL(10, 2) NOT NULL CHECK (precio >= 0),
    activo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE pedidos (
    pedido_id INTEGER PRIMARY KEY,
    cliente_id INTEGER NOT NULL REFERENCES clientes(cliente_id),
    fecha DATE NOT NULL,
    estado VARCHAR(30) NOT NULL
);

CREATE TABLE lineas_pedido (
    pedido_id INTEGER NOT NULL REFERENCES pedidos(pedido_id),
    producto_id INTEGER NOT NULL REFERENCES productos(producto_id),
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(10, 2) NOT NULL CHECK (precio_unitario >= 0),
    PRIMARY KEY (pedido_id, producto_id)
);
```

`PRIMARY KEY` marca la clave primaria. `REFERENCES` crea una referencia a la
clave de otra tabla. `NOT NULL` exige un valor; `UNIQUE` impide duplicados;
`CHECK` comprueba una condición; `DEFAULT` asigna un valor si no se indica
otro.

El tipo de relación entre estas tablas es:

- Un cliente puede tener muchos pedidos (**uno a muchos**).
- Un pedido puede incluir muchos productos y un producto puede aparecer en
  muchos pedidos (**muchos a muchos**); `lineas_pedido` representa esa
  relación y guarda la cantidad y el precio vendido.

Una **clave foránea** evita referencias a filas inexistentes. Para insertar
un pedido, primero debe existir su cliente.

La **normalización** organiza datos para reducir duplicaciones e
inconsistencias. Una idea práctica es guardar cada hecho en un lugar y
referenciarlo desde otras tablas: los datos de un cliente se guardan en
`clientes`, y los pedidos guardan su `cliente_id`. La **desnormalización**
duplica o precalcula algunos datos de forma controlada para facilitar o
acelerar lecturas; exige mantener esos valores sincronizados.

### Cambios en la estructura

Además de crear tablas, SQL permite modificar o retirar objetos:

| Instrucción | Función |
| --- | --- |
| `ALTER TABLE` | Añade, modifica o elimina columnas y restricciones |
| `DROP TABLE` | Elimina la tabla y su estructura; puede borrar sus datos |
| `TRUNCATE TABLE` | Vacía una tabla de forma rápida; detalles y posibilidad de reversión dependen del motor |

Estas instrucciones forman parte del lenguaje de definición de datos (DDL).

### Claves autogeneradas

La forma de generar identificadores automáticamente depende del motor. Por
ejemplo, PostgreSQL suele usar `GENERATED ... AS IDENTITY`, MySQL usa
`AUTO_INCREMENT` y SQLite tiene reglas propias para `INTEGER PRIMARY KEY`.
Consulta la documentación del motor antes de adaptar el esquema.

## 7. Funciones y agrupaciones

Las funciones de agregado resumen varias filas:

| Función | Resultado |
| --- | --- |
| `COUNT(*)` | Número de filas |
| `SUM(columna)` | Suma de valores |
| `AVG(columna)` | Promedio |
| `MIN(columna)` / `MAX(columna)` | Valor mínimo / máximo |

También hay funciones escalares, que devuelven un valor por cada fila o
expresión:

| Área | Funciones habituales | Uso |
| --- | --- | --- |
| Texto | `LOWER`, `UPPER`, `LENGTH`, `TRIM`, `SUBSTRING`, `CONCAT` | Cambiar mayúsculas, limpiar o combinar texto |
| Números | `ABS`, `ROUND`, `CEILING`, `FLOOR` | Calcular valor absoluto o redondear |
| Valores ausentes | `COALESCE`, `NULLIF` | Sustituir `NULL` o convertir un valor en `NULL` bajo una condición |
| Conversión | `CAST` | Cambiar explícitamente el tipo de una expresión |
| Fecha y hora | `CURRENT_DATE`, `CURRENT_TIMESTAMP`, funciones de suma y diferencia de fechas | Consultar o calcular fechas; la sintaxis varía por motor |

Los nombres, argumentos y resultados de algunas funciones cambian entre
sistemas gestores.

`GROUP BY` reúne filas que comparten un valor. `HAVING` filtra los grupos ya
agrupados; `WHERE` filtra filas antes de agrupar:

```sql
SELECT categoria, COUNT(*) AS cantidad_productos,
       AVG(precio) AS precio_medio
FROM productos
WHERE activo = TRUE
GROUP BY categoria
HAVING AVG(precio) > 10
ORDER BY precio_medio DESC;
```

Las columnas seleccionadas deben estar agrupadas o aparecer dentro de una
función de agregado, según las reglas habituales de SQL.

## 8. JOIN: consultar varias tablas

`JOIN` combina filas relacionadas. `INNER JOIN` devuelve las coincidencias
entre ambas tablas:

```sql
SELECT pedidos.pedido_id, clientes.nombre, pedidos.fecha, pedidos.estado
FROM pedidos
INNER JOIN clientes
    ON pedidos.cliente_id = clientes.cliente_id;
```

Un alias con `AS` acorta nombres largos:

```sql
SELECT p.pedido_id, c.nombre, p.fecha
FROM pedidos AS p
JOIN clientes AS c ON c.cliente_id = p.cliente_id;
```

`LEFT JOIN` conserva todas las filas de la tabla izquierda, aunque no haya
coincidencia a la derecha. Las columnas sin coincidencia aparecen como
`NULL`:

```sql
SELECT c.nombre, p.pedido_id
FROM clientes AS c
LEFT JOIN pedidos AS p ON p.cliente_id = c.cliente_id;
```

Otros tipos de unión amplían las posibilidades:

- `RIGHT JOIN` conserva todas las filas de la tabla derecha.
- `FULL OUTER JOIN` conserva las filas de ambos lados aunque no coincidan;
  algunos motores no lo ofrecen directamente.
- `CROSS JOIN` genera todas las combinaciones entre las filas de ambas tablas.
- Una **autounión** (*self join*) une una tabla consigo misma, por ejemplo una
  tabla de empleados con una columna `jefe_id` que apunta a otro empleado.

Para calcular el importe de cada pedido, une las líneas y los productos:

```sql
SELECT lp.pedido_id,
       SUM(lp.cantidad * lp.precio_unitario) AS total
FROM lineas_pedido AS lp
GROUP BY lp.pedido_id;
```

El precio unitario se guarda en la línea del pedido para conservar el precio
vendido, aunque después cambie el precio actual del producto.

## 9. Subconsultas y CTE

Una **subconsulta** es una consulta dentro de otra. `IN` permite filtrar con
los resultados de una subconsulta:

```sql
SELECT nombre
FROM clientes
WHERE cliente_id IN (
    SELECT cliente_id
    FROM pedidos
    WHERE estado = 'enviado'
);
```

Una **CTE** (*Common Table Expression*, expresión de tabla común) es un
resultado temporal con nombre, definido con `WITH`. Puede hacer más legible
una consulta larga:

```sql
WITH total_por_pedido AS (
    SELECT pedido_id,
           SUM(cantidad * precio_unitario) AS total
    FROM lineas_pedido
    GROUP BY pedido_id
)
SELECT pedido_id, total
FROM total_por_pedido
WHERE total > 100
ORDER BY total DESC;
```

Una CTE existe solo durante esa consulta; no crea una tabla permanente.

Las operaciones de conjuntos combinan resultados compatibles: `UNION`
combina y elimina duplicados; `UNION ALL` conserva duplicados; `INTERSECT`
devuelve filas comunes y `EXCEPT` devuelve filas que aparecen solo en el
primer resultado. La disponibilidad de las dos últimas varía por motor.

`CASE` permite producir un resultado distinto según una condición:

```sql
SELECT nombre, precio,
       CASE
           WHEN precio >= 100 THEN 'alto'
           WHEN precio >= 25 THEN 'medio'
           ELSE 'bajo'
       END AS nivel_precio
FROM productos;
```

Las **funciones de ventana** calculan un valor sobre un conjunto de filas y
conservan una fila por resultado. `OVER (PARTITION BY ...)` define los grupos
para el cálculo sin agrupar el resultado final:

```sql
SELECT pedido_id,
       producto_id,
       cantidad * precio_unitario AS subtotal,
       SUM(cantidad * precio_unitario)
           OVER (PARTITION BY pedido_id) AS total_pedido
FROM lineas_pedido;
```

Las funciones de ventana están disponibles en los motores modernos; la lista
de funciones exacta depende del sistema.

Funciones de ventana frecuentes incluyen `ROW_NUMBER` (numeración de filas),
`RANK` y `DENSE_RANK` (clasificaciones), `LAG` y `LEAD` (leer valores de filas
anteriores o siguientes) y agregados como `SUM(...) OVER (...)`.

## 10. Vistas, índices y transacciones

Una **vista** guarda una consulta con nombre. Al consultarla, muestra datos
de las tablas subyacentes:

```sql
CREATE VIEW pedidos_con_cliente AS
SELECT p.pedido_id, c.nombre, p.fecha, p.estado
FROM pedidos AS p
JOIN clientes AS c ON c.cliente_id = p.cliente_id;

SELECT * FROM pedidos_con_cliente;
```

Un **índice** ayuda a encontrar filas con más rapidez en ciertas consultas.
Puede ocupar espacio y hacer más lentas algunas escrituras, así que no hace
falta crear uno para cada columna. Las claves primarias suelen tener un
índice creado por el motor.

```sql
CREATE INDEX idx_pedidos_cliente ON pedidos(cliente_id);
```

Una **transacción** agrupa operaciones para que se confirmen juntas o se
deshagan juntas. `COMMIT` confirma; `ROLLBACK` revierte los cambios aún no
confirmados. El soporte y el comportamiento exacto dependen del motor y de la
herramienta que uses.

Las propiedades ACID describen garantías comunes de las transacciones:

- **Atomicidad:** todas las operaciones se confirman o ninguna.
- **Consistencia:** las restricciones se mantienen antes y después.
- **Aislamiento:** las transacciones concurrentes no ven estados parciales
  como si fueran definitivos.
- **Durabilidad:** los cambios confirmados sobreviven a fallos, según las
  garantías del sistema.

```sql
BEGIN;

UPDATE productos
SET precio = precio * 1.05
WHERE categoria = 'libros';

-- Si el resultado es correcto:
COMMIT;
-- Si detectas un error antes de confirmar, usa ROLLBACK en vez de COMMIT.
```

## 11. NULL, errores comunes y buenas prácticas

`NULL` significa que falta un valor o que se desconoce. No equivale a cero ni
a texto vacío. Para buscar valores nulos, usa `IS NULL` o `IS NOT NULL`, no
`= NULL`:

```sql
SELECT nombre
FROM clientes
WHERE telefono IS NULL;
```

Errores comunes:

- Olvidar `WHERE` en un `UPDATE` o `DELETE`.
- Intentar comparar con `= NULL`.
- Usar una columna que no existe o confundir su nombre.
- Combinar varias tablas sin indicar cómo se relacionan, lo que puede
  multiplicar las filas del resultado.
- Usar `SELECT *` en una consulta final cuando solo hacen falta unas columnas.
- Confiar en un orden fijo sin escribir `ORDER BY`.
- Construir SQL uniendo texto que contiene datos recibidos de una persona.

En aplicaciones, usa **consultas parametrizadas** para pasar valores. Así la
biblioteca de base de datos separa la instrucción SQL de los datos y reduce
el riesgo de inyección SQL. La sintaxis de parámetros depende del lenguaje y
su biblioteca.

## 12. Seguridad, automatización y administración

### Usuarios, roles y privilegios

Los gestores de bases de datos pueden distinguir usuarios, roles y
privilegios. `GRANT` concede permisos; `REVOKE` los retira. Se recomienda dar
solo los permisos necesarios para cada tarea y no usar una cuenta de
administración en una aplicación normal. La creación de usuarios y la
sintaxis de permisos dependen del motor.

```sql
GRANT SELECT ON productos TO analista;
REVOKE SELECT ON productos FROM analista;
```

### Funciones, procedimientos y disparadores

Una **función almacenada** ejecuta una operación y puede devolver un valor.
Un **procedimiento almacenado** reúne instrucciones ejecutables en el
servidor. Un **disparador** (*trigger*) ejecuta una acción automáticamente
cuando ocurre un evento, como insertar o modificar una fila. Su sintaxis,
lenguajes disponibles y reglas varían entre sistemas.

Estas herramientas pueden centralizar reglas, pero también hacen que parte
del comportamiento de una aplicación viva dentro de la base de datos.

### Migraciones y cambios de esquema

Una **migración** registra un cambio versionado en la estructura de la base
de datos, como añadir una columna o crear un índice. Permite aplicar los
cambios en varios entornos de forma ordenada y documentar la evolución del
esquema. Las herramientas de migración suelen pertenecer al entorno de
desarrollo, no al lenguaje SQL estándar.

### Rendimiento y análisis

El optimizador del motor decide cómo ejecutar una consulta. `EXPLAIN` muestra
el plan estimado; algunos motores ofrecen una opción para medir la ejecución
real, como `EXPLAIN ANALYZE`. El formato y el efecto de estas opciones varían.

Para mejorar una consulta se revisan el plan de ejecución, los índices,
las condiciones de unión, la cantidad de filas leídas y el volumen de datos
devuelto. Añadir índices sin medir puede ralentizar escrituras y ocupar
espacio sin mejorar las consultas importantes.

### Operaciones analíticas y operacionales

Las bases **OLTP** (*Online Transaction Processing*) atienden operaciones
diarias con muchas lecturas y escrituras pequeñas, como registrar pedidos.
Las bases **OLAP** (*Online Analytical Processing*) se orientan al análisis
de grandes conjuntos de datos, informes y agregaciones. SQL se utiliza en
ambos contextos, aunque el diseño y las herramientas suelen ser distintos.

### Copias de seguridad y recuperación

Las copias de seguridad y su restauración son tareas de administración de
bases de datos. Cada motor ofrece herramientas y formatos propios; una copia
solo es útil si se puede restaurar y si se conoce el punto al que se puede
recuperar la información.

## 13. Ejemplo integrado: resumen de ventas

Este ejemplo combina relaciones, uniones, agregaciones y valores ausentes
para mostrar el número de pedidos y el importe total por cliente. Incluye
también a clientes que aún no tienen pedidos. `COALESCE(valor, 0)` devuelve
`valor` si no es `NULL` y cero si falta:

```sql
SELECT c.cliente_id,
       c.nombre,
       COUNT(DISTINCT p.pedido_id) AS numero_pedidos,
       COALESCE(SUM(lp.cantidad * lp.precio_unitario), 0) AS total_vendido
FROM clientes AS c
LEFT JOIN pedidos AS p ON p.cliente_id = c.cliente_id
LEFT JOIN lineas_pedido AS lp ON lp.pedido_id = p.pedido_id
GROUP BY c.cliente_id, c.nombre
ORDER BY total_vendido DESC;
```

`COUNT(DISTINCT ...)` cuenta cada pedido una sola vez aunque tenga varias
líneas. `COALESCE` convierte en cero el total de clientes sin ventas.

## 14. Áreas relacionadas y glosario

| Término | Significado |
| --- | --- |
| `SELECT` | Leer datos |
| `INSERT` | Añadir filas |
| `UPDATE` | Cambiar datos existentes |
| `DELETE` | Borrar filas |
| `WHERE` | Filtrar filas |
| `ORDER BY` | Ordenar resultados |
| `GROUP BY` | Agrupar filas para resumirlas |
| `HAVING` | Filtrar grupos |
| `UNION` | Combinar resultados de consultas compatibles |
| `CASE` | Elegir un resultado según condiciones |
| `GRANT` / `REVOKE` | Conceder / retirar privilegios |
| `JOIN` | Combinar tablas relacionadas |
| `OVER` | Aplicar una función de ventana sobre filas relacionadas |
| `PRIMARY KEY` | Identificador único de cada fila |
| `FOREIGN KEY` | Referencia a una fila de otra tabla |
| `NULL` | Valor ausente o desconocido |
| Transacción | Grupo de operaciones que se confirma o revierte como unidad |
| Índice | Estructura que puede acelerar ciertas búsquedas |
| Vista | Consulta guardada con un nombre |

### Recursos oficiales

- [Lenguaje SQL de PostgreSQL](https://www.postgresql.org/docs/current/sql.html)
- [SQL entendido por SQLite](https://www.sqlite.org/lang.html)
- [Instrucciones SQL de MySQL 8.4](https://dev.mysql.com/doc/refman/8.4/en/sql-statements.html)
- [Referencia de Transact-SQL de SQL Server](https://learn.microsoft.com/en-us/sql/t-sql/language-reference?view=sql-server-ver16)
