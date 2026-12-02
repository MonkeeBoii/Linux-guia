# Crear un repositorio en GitHub y subir archivos

Sustituye los marcadores entre `< >` por los datos de tu cuenta y tu repositorio.

## 1. Crea el repositorio

1. Abre [github.com/new](https://github.com/new).
2. En **Owner**, selecciona tu cuenta de GitHub.
3. En **Repository name**, escribe `<nombre-del-repositorio>`.
4. Elige si el repositorio será **Public** o **Private**.
5. Si vas a subir archivos que ya tienes en tu ordenador, deja sin marcar **Add a README file**, **Add .gitignore** y **Choose a license**.
6. Selecciona **Create repository**.

## 2. Comprueba los permisos del token

En GitHub, abre [Personal access tokens](https://github.com/settings/personal-access-tokens) y revisa el token que vas a usar.

- **Fine-grained token:** en **Repository access**, selecciona `<nombre-del-repositorio>`. En **Repository permissions**, concede a **Contents** el permiso **Read and write**.
- **Classic token:** debe tener el permiso `repo`.

No compartas el token en chats ni lo escribas en la URL.

## 3. Añade los archivos y crea un commit

En una terminal abierta dentro de la carpeta de los archivos que quieres subir, ejecuta:

```bash
git add .
git commit -m "<mensaje-del-commit>"
```

Reemplaza `<mensaje-del-commit>` por una descripción breve de los cambios.

## 4. Configura el enlace del repositorio

En GitHub, copia el enlace HTTPS del repositorio y configúralo:

```bash
git remote set-url origin <enlace>
```

## 5. Elige cómo guardar las credenciales

### Opción 1: guardarlas con el almacén de credenciales de Git

Ejecuta:

```bash
git config --global credential.helper store
```

Después, realiza el primer push. Reemplaza `<rama>` por el nombre de la rama que quieres subir:

```bash
git push -u origin <rama>
```

Cuando aparezca la solicitud de usuario, escribe tu nombre de usuario de GitHub. Cuando pida la contraseña, pega el token, no la contraseña de tu cuenta. No verás los caracteres mientras lo introduces; es normal. Git guardará las credenciales para los siguientes `push` y `pull`.

**Importante:** este método guarda el token en texto plano en `~/.git-credentials`. Usa esta opción solo si entiendes ese riesgo y el equipo es de confianza.

### Opción 2: usar Git Credential Manager

[Git Credential Manager](https://github.com/git-ecosystem/git-credential-manager) permite almacenar las credenciales mediante un gestor seguro compatible con tu sistema. Consulta su documentación para instalarlo y configurarlo. Después, realiza el primer push con el comando siguiente, sustituyendo `<rama>` por el nombre de la rama, y sigue el inicio de sesión que aparezca:

```bash
git push -u origin <rama>
```

Una vez configurado el seguimiento de la rama, los siguientes envíos se realizan con:

```bash
git push
```
