# Guía para aprender Rust

**Objetivo:** aprender los fundamentos de Rust, entender su sistema de
propiedad y construir programas pequeños usando las herramientas habituales
del lenguaje.

Rust puede parecer estricto al principio: los mensajes del compilador son
parte del aprendizaje y ayudan a encontrar problemas antes de ejecutar el
programa. Esta guía está pensada para Linux, aunque los ejemplos también
funcionan en macOS y Windows. Es útil conocer la terminal y algún lenguaje
de programación; si es tu primer lenguaje, avanza sin prisa.

## Cómo usar esta guía

1. Crea una carpeta para tus ejercicios y guarda cada práctica.
2. Escribe el código y modifícalo; no te limites a copiarlo.
3. Cuando haya un error, lee la línea indicada y la sugerencia del
   compilador. Para una explicación, usa `rustc --explain CODIGO`.
4. Repite los ejercicios con distintos datos y casos límite.

Los bloques marcados como comandos se escriben en la terminal. Los bloques
de Rust que muestran una función completa se pueden pegar en `src/main.rs`;
los fragmentos más breves (por ejemplo, una declaración `let`) van dentro
de `fn main() { ... }` o de la función indicada. Si Cargo señala que un
fragmento no está en el lugar adecuado, comprueba primero si le falta ese
contexto.

### Ruta de estudio sugerida

Avanza a tu ritmo; puedes dedicar una sesión a cada punto:

1. Instala Rust y ejecuta `cargo new` y `cargo run`.
2. Practica variables, tipos, condiciones, bucles y funciones.
3. Dedica tiempo a propiedad y referencias: intenta explicar por qué el
   compilador acepta o rechaza cada cambio.
4. Modela información con `struct`, `enum`, `Option` y `Result`.
5. Practica colecciones, iteradores y pruebas.
6. Construye el proyecto final por partes y vuelve a él para mejorarlo.

**Meta de cada sesión:** terminar con un programa pequeño que compile y una
idea que puedas explicar con tus palabras. No es necesario memorizar todos
los símbolos de una vez; puedes volver a consultar la tabla.

**Meta final:** crear una aplicación de terminal que lea datos, los valide,
los guarde en un archivo y permita consultarlos.

## Índice

1. [Preparar el entorno](#1-preparar-el-entorno)
2. [Primer programa y Cargo](#2-primer-programa-y-cargo)
3. [Variables, tipos y expresiones](#3-variables-tipos-y-expresiones)
4. [Decisiones y bucles](#4-decisiones-y-bucles)
5. [Símbolos y notación básica](#5-símbolos-y-notación-básica)
6. [Funciones](#6-funciones)
7. [Propiedad y préstamo](#7-propiedad-y-préstamo)
8. [Structs y enums](#8-structs-y-enums)
9. [Colecciones y errores](#9-colecciones-y-errores)
10. [Genéricos, traits e iteradores](#10-genéricos-traits-e-iteradores)
11. [Pruebas y herramientas](#11-pruebas-y-herramientas)
12. [Proyecto final](#12-proyecto-final-lista-de-tareas)
13. [Recursos y chuleta](#13-recursos-y-chuleta)

---

## 1. Preparar el entorno

La forma recomendada para la mayoría de personas es instalar Rust con
**rustup**, que también instala Cargo (el gestor de proyectos y paquetes).
En Linux o macOS, consulta [las instrucciones oficiales](https://www.rust-lang.org/tools/install)
y sigue los pasos para tu sistema. El comando oficial para sistemas Unix es:

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

Este comando descarga y ejecuta el instalador oficial; lee las indicaciones
que aparecen en la terminal. En Windows, usa el instalador de la página
oficial; puede hacer falta instalar las herramientas de C++ de Visual Studio.
Si los comandos no aparecen al terminar, abre una terminal nueva.

```bash
rustc --version
cargo --version
rustup --version
```

`rustc` es el compilador, `cargo` gestiona proyectos y `rustup` administra
versiones y componentes. Empieza con el canal estable.

## 2. Primer programa y Cargo

También puedes probar Rust sin instalarlo en el
[Rust Playground](https://play.rust-lang.org/). Para trabajar en tu equipo:

```bash
cargo new hola_rust
cd hola_rust
cargo run
```

Cargo crea `src/main.rs` y `Cargo.toml`. `cargo run` compila y ejecuta el
programa. El archivo inicial contiene:

```rust
fn main() {
    println!("¡Hola, Rust!");
}
```

`main` es el punto de entrada. `println!` es una macro (se reconoce por `!`)
que imprime texto y termina la línea. Prueba a imprimir tu nombre.

```bash
cargo check   # comprueba errores rápidamente
cargo build   # compila
cargo run     # compila y ejecuta
```

**Práctica:** imprime tres líneas: un saludo, el nombre del lenguaje y una
meta que tengas al aprenderlo.

## 3. Variables, tipos y expresiones

Las variables son inmutables por defecto. Añade `mut` para poder cambiar un
valor:

```rust
fn main() {
    let nombre = "Ada";
    let mut puntos = 10;
    puntos += 5;
    println!("{nombre} tiene {puntos} puntos");
}
```

Rust suele deducir el tipo. Algunos tipos básicos son `i32` (entero con
signo), `u32` (entero sin signo), `f64` (decimal), `bool` y `char` (un
carácter Unicode). `String` sirve para texto que puede crecer o modificarse.

```rust
let edad: u8 = 16;
let altura = 1.72_f64;
let inicial = 'R';
let activo = true;
let mensaje = String::from("Rust");
```

Las constantes usan `const`, deben tener tipo explícito y no cambian:

```rust
const SEGUNDOS_POR_MINUTO: u32 = 60;
```

Las expresiones producen un valor. En una función, la expresión final sin
punto y coma es el valor que devuelve:

```rust
fn doble(numero: i32) -> i32 {
    numero * 2
}
```

**Práctica:** calcula el precio final de un producto usando variables para
el precio y el descuento. Imprime el resultado con formato.

## 4. Decisiones y bucles

`if` es una expresión y la condición debe ser `bool`:

```rust
let temperatura = 18;
let estado = if temperatura >= 20 { "templado" } else { "fresco" };
println!("Está {estado}");
```

`loop` se repite hasta `break`; `while` depende de una condición y `for`
recorre rangos o colecciones:

```rust
for numero in 1..=5 {
    println!("{numero}");
}
```

`1..=5` incluye el 5; `1..5` no lo incluye. `match` permite manejar varios
casos y exige cubrirlos todos:

```rust
let nota = 4;
match nota {
    5 => println!("Excelente"),
    3 | 4 => println!("Aprobado"),
    0..=2 => println!("Sigue practicando"),
    _ => println!("Nota fuera de rango"),
}
```

**Práctica:** muestra los números del 1 al 20 e indica para cada uno si es
par o impar. Después, clasifica una temperatura como fría, templada o cálida.

## 5. Símbolos y notación básica

Al principio, parte de la dificultad puede estar en leer los símbolos. Esta
tabla resume los más frecuentes de los ejemplos:

| Símbolo | Para qué sirve | Ejemplo |
| --- | --- | --- |
| `&` | Prestar un valor mediante una referencia de lectura. | `mostrar(&numero)` |
| `&mut` | Prestar un valor permitiendo modificarlo. | `cambiar(&mut numero)` |
| `&&` | Referencia a otra referencia; puede aparecer en condiciones de iteradores. | `|&&numero| numero > 0` |
| `*` | Multiplicar o acceder al valor al que apunta una referencia. | `2 * 3`, `*referencia` |
| `::` | Acceder a una función o elemento asociado a un tipo o módulo. | `String::from("hola")` |
| `.` | Acceder a un campo o llamar a un método de un valor. | `texto.len()` |
| `!` | Indicar que se llama a una macro. | `println!("Hola")` |
| `=` | Asignar un valor. | `let edad = 12;` |
| `==` | Comparar si dos valores son iguales; resulta en `true` o `false`. | `edad == 12` |
| `!=` | Comparar si dos valores son distintos. | `edad != 0` |
| `>` / `<` | Comparar si un valor es mayor o menor. | `edad > 10` |
| `>=` / `<=` | Comparar si es mayor o igual, o menor o igual. | `edad >= 10` |
| `+=` | Sumar al valor actual y guardar el resultado. | `puntos += 1` |
| `->` | Indicar el tipo que devuelve una función. | `fn edad() -> u8` |
| `=>` | Separar el patrón de la acción o resultado en `match`. | `Some(x) => x` |
| `..` | Rango que excluye el límite final. | `1..5` recorre 1, 2, 3 y 4 |
| `..=` | Rango que incluye el límite final. | `1..=5` también recorre el 5 |
| `:` | Indicar el tipo de una variable o parámetro. | `let edad: u8 = 12;` |
| `;` | Terminar una instrucción. | `let total = 2 + 3;` |
| `{}` | Agrupar código; dentro de texto con formato, insertar un valor. | `if ok { ... }`, `"Hola {nombre}"` |
| `//` | Empezar un comentario que el compilador ignora. | `// nota` |
| `\|x\|` | Escribir una clausura breve (función anónima). | `\|x\| x + 1` |

### ¿Qué significa `&numero`?

Supón que tienes un número y una función que lo consulta. Pasarlo con `&`
presta una referencia al valor; la función puede leerlo, pero no se convierte
en su propietaria:

```rust
fn mostrar(numero: &i32) {
    println!("El número es {numero}");
}

fn main() {
    let numero = 42;
    mostrar(&numero); // prestamos numero a mostrar
    println!("Sigue aquí: {numero}");
}
```

En `&i32`, el ampersand forma parte del tipo del parámetro: la función espera
una referencia a un entero. En `&numero`, se crea la referencia al llamar a
la función. Las referencias sirven con otros tipos también, como `&String`.

### ¿Qué significan `&mut` y `&&`?

`&mut valor` presta el valor permitiendo cambiarlo. La variable debe ser
mutable y no puede haber otros préstamos activos que entren en conflicto:

```rust
let mut numero = 10;
let referencia = &mut numero;
*referencia += 1;
println!("{numero}"); // 11
```

Aquí `*referencia` accede al valor al que apunta la referencia para poder
actualizarlo. No hace falta usar `*` para leer o cambiar campos en muchos
casos: Rust lo gestiona automáticamente.

`&&` no es un operador especial: son dos `&` juntos, es decir, una referencia
a otra referencia. Puede aparecer en un `filter` porque `filter` presta cada
elemento a la condición. Por ejemplo, si iteramos sobre `Vec<i32>`, `iter()`
produce referencias `&i32` y la condición de `filter` recibe una referencia
adicional `&&i32`:

```rust
let numeros = vec![1, 2, 3, 4];
let pares: Vec<i32> = numeros
    .iter()
    .filter(|&&numero| numero % 2 == 0)
    .copied()
    .collect();
```

En `|&&numero|`, las dos referencias se desempaquetan para usar `numero` como
un `i32`. La sintaxis de patrones puede parecer avanzada; una forma más
explícita, útil mientras aprendes, es:

```rust
let pares: Vec<i32> = numeros
    .iter()
    .filter(|referencia| **referencia % 2 == 0)
    .copied()
    .collect();
```

El primer `*` llega desde `&&i32` a `&i32`; el segundo llega al `i32`. En el
ejemplo de la sección de iteradores también se usa `map` para calcular los
cuadrados.

### ¿Qué significa `::`?

`::` separa un nombre de módulo o tipo de una función, constante o elemento
que contiene. Se lee como “dentro de” o “asociado a”:

```rust
let texto = String::from("hola"); // from está asociado al tipo String
let longitud = texto.len();        // len es un método del valor texto
let resultado = std::cmp::max(3, 8); // max está dentro de std::cmp
```

En `String::from`, `from` crea un `String` y se llama usando el tipo, por eso
va `::`. En `texto.len()`, `len` usa un valor concreto, por eso va un punto.
`std` es la biblioteca estándar de Rust; `cmp` contiene funciones de
comparación. También se usa `::` al nombrar variantes, como `Option::Some`.

### Otros detalles pequeños

- `let nombre = ...` crea una variable. `let mut nombre = ...` permite
  cambiarla después.
- `"texto"` es texto; `'x'` es un único carácter.
- `=>` no significa “mayor o igual”; esa comparación se escribe `>=`.

**Práctica:** explica con tus palabras la diferencia entre `&numero`,
`&mut numero`, `String::from("hola")` y `texto.len()`.

## 6. Funciones

Las funciones se declaran con `fn`. Los parámetros llevan tipo y el tipo de
retorno aparece después de `->`:

```rust
fn sumar(a: i32, b: i32) -> i32 {
    a + b
}
```

Divide el problema en funciones pequeñas con nombres claros. Al crecer el
proyecto, separa el código en módulos y haz públicos con `pub` solo los
elementos que deban usarse desde otros módulos.

**Práctica:** crea funciones para calcular el área de un rectángulo y para
decir si un número es positivo, negativo o cero.

## 7. Propiedad y préstamo

La propiedad (ownership) es una regla central de Rust: cada valor tiene un
propietario y, cuando deja de usarse, Rust puede liberar el valor
automáticamente. Esto permite gestionar memoria sin un recolector de basura.

Los tipos simples como enteros se copian al asignarlos. Algunos valores,
como `String`, se mueven:

```rust
let texto1 = String::from("hola");
let texto2 = texto1;
// println!("{texto1}"); // error: el valor se movió a texto2
println!("{texto2}");
```

Para un `String` independiente se puede usar `clone()`. A menudo es mejor
prestarlo con una referencia:

```rust
fn contar_letras(texto: &String) -> usize {
    texto.len()
}

fn main() {
    let palabra = String::from("hola");
    println!("{} letras", contar_letras(&palabra));
    println!("Sigue disponible: {palabra}");
}
```

`&String` permite leer sin tomar propiedad. Para modificar a través de una
referencia se usa `&mut`. Solo puede haber una referencia mutable activa;
como regla práctica, puedes tener varias referencias de lectura o una de
escritura. Para más detalle, consulta el capítulo oficial sobre
[propiedad](https://doc.rust-lang.org/book/ch04-00-understanding-ownership.html).

**Práctica:** crea una función que reciba una referencia a un texto e
imprima su longitud; luego crea otra que reciba `&mut String` y añada `!`.

## 8. Structs y enums

Un `struct` agrupa datos relacionados:

```rust
struct Libro {
    titulo: String,
    paginas: u32,
    leido: bool,
}

fn main() {
    let libro = Libro {
        titulo: String::from("El principito"),
        paginas: 96,
        leido: false,
    };
    println!("{}: {} páginas", libro.titulo, libro.paginas);
}
```

Los métodos se definen en un bloque `impl`; el parámetro `&self` presta la
instancia actual.

Un `enum` representa una opción entre variantes. `Option<T>` representa un
valor presente (`Some`) o ausente (`None`):

```rust
fn main() {
    let usuario: Option<&str> = Some("Luna");
    match usuario {
        Some(nombre) => println!("Hola, {nombre}"),
        None => println!("No hay usuario"),
    }
}
```

Rust obliga a tratar el caso en que el valor falta, en vez de permitir usar
un nulo accidentalmente.

**Práctica:** define un `struct` para una película y un `enum` para indicar
si está disponible, prestada o pendiente de reparación.

## 9. Colecciones y errores

`Vec<T>` es una lista que puede crecer, `HashMap<K, V>` relaciona claves y
valores, y `String` almacena texto modificable.

```rust
let mut notas = vec![8, 7, 10];
notas.push(9);
for nota in &notas {
    println!("{nota}");
}
```

Para operaciones que pueden fallar, Rust usa `Result<T, E>`: `Ok(valor)` es
éxito y `Err(error)` representa un problema. El operador `?` devuelve el
error a quien llamó a la función:

```rust
use std::fs;
use std::io;

fn leer_archivo(ruta: &str) -> Result<String, io::Error> {
    let contenido = fs::read_to_string(ruta)?;
    Ok(contenido)
}
```

No supongas que un archivo existe. Muestra un mensaje útil si falla. Reserva
`panic!` para errores irrecuperables; para entradas normales del usuario,
valida y devuelve un error manejable.

**Práctica:** guarda nombres en un `Vec<String>`, busca uno y muestra un
mensaje si falta. Luego lee un archivo y gestiona el caso en que no exista.

## 10. Genéricos, traits e iteradores

Los genéricos permiten escribir funciones para varios tipos. Un `trait`
describe capacidades compartidas. No necesitas memorizar estos temas de
entrada: primero aprende a reconocer cómo los usan las bibliotecas.

Los iteradores transforman y filtran colecciones:

```rust
let numeros = vec![1, 2, 3, 4, 5, 6];
let cuadrados_pares: Vec<i32> = numeros
    .iter()
    .filter(|&&numero| numero % 2 == 0)
    .map(|&numero| numero * numero)
    .collect();
```

`iter()` recorre por referencia, `filter` conserva los elementos que
cumplen una condición, `map` transforma y `collect` reúne el resultado.

**Práctica:** filtra los precios mayores que un límite y calcula su suma.

## 11. Pruebas y herramientas

Cargo integra pruebas. Añade una sección como esta al archivo o módulo:

```rust
#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sumar_dos_numeros() {
        assert_eq!(sumar(2, 3), 5);
    }
}
```

Ejecuta `cargo test`. Usa `cargo fmt` para aplicar el formato estándar y
`cargo clippy` para recibir sugerencias de estilo y posibles errores
comunes. Si alguno de esos comandos no está instalado, puedes añadir los
componentes oficiales con `rustup component add rustfmt clippy`. Puedes
añadir bibliotecas externas editando `Cargo.toml` y luego ejecutando
`cargo build`; lee su documentación y elige dependencias adecuadas.

**Práctica:** prueba los casos habituales y entradas límite, como una lista
vacía o el número cero.

## 12. Proyecto final: lista de tareas

Crea un programa de terminal llamado `tareas` que administre pendientes.
Constrúyelo por etapas:

1. Define `struct Tarea` con descripción y estado.
2. Guarda tareas en `Vec<Tarea>`.
3. Implementa funciones para añadir, listar y completar tareas.
4. Lee opciones con `std::io` y valida la entrada; rechaza opciones
   desconocidas.
5. Guarda y carga tareas desde un archivo. Gestiona errores de lectura y
   escritura.
6. Separa la lógica de la interacción con terminal para poder probarla.
7. Añade pruebas para las funciones de añadir y completar.

**Criterios para terminar:** funciona con una lista vacía, rechaza opciones
inválidas, conserva datos entre ejecuciones y las pruebas pasan.

## 13. Recursos y chuleta

Recursos oficiales y gratuitos:

- [The Rust Programming Language (The Book)](https://doc.rust-lang.org/book/)
- [Rust by Example](https://doc.rust-lang.org/rust-by-example/)
- [Documentación estándar](https://doc.rust-lang.org/std/)
- [Rust Playground](https://play.rust-lang.org/)

Comandos de referencia:

```bash
cargo new proyecto  # crear proyecto
cargo run           # compilar y ejecutar
cargo check         # comprobar rápidamente
cargo test          # ejecutar pruebas
cargo fmt           # dar formato
cargo clippy        # revisar sugerencias
rustc --explain E0382  # explicar un error concreto
```

Cuando completes el proyecto puedes continuar con programación asíncrona,
servidores web, herramientas de línea de comandos, bases de datos o sistemas.
Aprende esos temas de uno en uno: primero practica propiedad, errores y
pruebas.
