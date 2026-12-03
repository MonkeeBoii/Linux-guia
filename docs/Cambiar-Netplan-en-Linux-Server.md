# Cambiar la configuración de Netplan en Ubuntu Server

Esta guía explica cómo modificar la red de un servidor Ubuntu usando Netplan. Los ejemplos son para una interfaz Ethernet; adapta los nombres y valores a tu red.

> **Cuidado si estás conectado por SSH:** un error en la IP, la ruta o el DNS puede cortar la conexión. Si puedes, ten acceso a la consola del servidor o a la consola del proveedor. Para probar cambios remotos usa `netplan try` y confirma solo si la conexión sigue funcionando.

## 1. Consultar la configuración actual

Conéctate al servidor y revisa las interfaces, rutas y archivos existentes:

```bash
ip -br addr
ip route
ls -l /etc/netplan/
sudo netplan get
```

Anota el nombre de la interfaz, por ejemplo `enp1s0` o `ens18`. No des por hecho que se llama `eth0`. Revisa también todos los archivos YAML de `/etc/netplan/`: sus configuraciones pueden combinarse.

## 2. Hacer una copia de seguridad

Antes de editar, guarda una copia de los archivos actuales:

```bash
sudo cp -a /etc/netplan "/etc/netplan.backup-$(date +%Y%m%d-%H%M%S)"
```

## 3. Editar el archivo

Identifica el archivo que contiene la configuración de la interfaz. Puede llamarse, por ejemplo, `00-installer-config.yaml` o `50-cloud-init.yaml`. Edita el archivo existente con un editor como `nano` o `vim`:

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

Usa el nombre real del archivo. Si lo genera una herramienta de aprovisionamiento o `cloud-init`, los cambios podrían reemplazarse más adelante; consulta cómo administra la red ese servidor antes de cambiarlo.

### Opción A: obtener la dirección por DHCP

```yaml
network:
  version: 2
  ethernets:
    enp1s0:
      dhcp4: true
```

### Opción B: configurar una dirección fija

Sustituye los valores de ejemplo por los datos asignados para tu red. En `addresses`, `/24` es el prefijo de red (equivalente a la máscara `255.255.255.0` en este ejemplo).

```yaml
network:
  version: 2
  ethernets:
    enp1s0:
      dhcp4: false
      addresses:
        - 192.0.2.20/24
      routes:
        - to: default
          via: 192.0.2.1
      nameservers:
        addresses:
          - 192.0.2.53
          - 192.0.2.54
```

Las direcciones `192.0.2.x` son valores reservados para documentación: **no los copies literalmente**. Usa la IP, puerta de enlace y DNS correctos de tu red. Comprueba también que la IP fija no esté ya asignada a otro equipo.

Respeta la indentación YAML con espacios; no uses tabuladores. Cambia `enp1s0` por el nombre de interfaz que viste en el paso 1. Si el archivo original contiene otras interfaces o ajustes necesarios, consérvalos.

## 4. Validar y probar el cambio

Puedes limitar los permisos del archivo a root:

```bash
sudo chmod 600 /etc/netplan/00-installer-config.yaml
```

Sustituye el nombre por el archivo que editaste. Después, comprueba que Netplan puede generar la configuración y pruébala con reversión automática:

```bash
sudo netplan generate
sudo netplan try
```

`netplan try` aplica temporalmente los cambios y espera confirmación; normalmente el plazo es de 120 segundos. Comprueba que sigues conectado y que la red funciona antes de confirmar en la terminal. Si no confirmas, Netplan intenta volver a la configuración anterior. Si la prueba se cancela o vence el plazo, verifica igualmente el estado de la red y los archivos.

Si estás trabajando desde una consola local o tienes otra forma de recuperar el servidor, también puedes aplicar directamente con:

```bash
sudo netplan apply
```

## 5. Comprobar la conexión

Después de confirmar, comprueba la dirección, la ruta y la resolución DNS:

```bash
ip -br addr
ip route
resolvectl status
```

Prueba además la conectividad con la puerta de enlace y con un destino que sepas que debe estar disponible en tu red. Si algo falla, revisa la indentación, el nombre de interfaz, el prefijo de red, la puerta de enlace y los DNS.

## Referencias

- [Documentación oficial de Netplan: guías y ejemplos](https://netplan.readthedocs.io/en/stable/howto/)
- [Documentación oficial de `netplan try`](https://netplan.readthedocs.io/en/stable/netplan-try/)
- [Documentación oficial de `netplan apply`](https://netplan.readthedocs.io/en/stable/netplan-apply/)
