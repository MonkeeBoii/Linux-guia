# Crear un Live USB con `dd`

Esta guía sirve para escribir una imagen ISO compatible en una memoria USB desde Linux.

> **Atención:** `dd` sobrescribe el dispositivo indicado y borra todos sus datos. Si eliges el disco equivocado, puedes borrar el sistema o tus archivos. Desconecta otros discos extraíbles y comprueba el dispositivo por tamaño y modelo antes de continuar. Si no estás seguro, no ejecutes el comando.

## 1. Identifica la memoria USB

Con la memoria desconectada, ejecuta:

```bash
lsblk -o NAME,SIZE,MODEL,TRAN,MOUNTPOINTS
```

Conecta la memoria y vuelve a ejecutar el comando. El dispositivo nuevo que aparezca corresponde a la USB. Anota su nombre y comprueba su tamaño y modelo. Usa el dispositivo completo, no una partición. Por ejemplo, el destino debe tener la forma `/dev/DISPOSITIVO_USB`, no `/dev/DISPOSITIVO_USB1`.

## 2. Desmonta las particiones de la memoria

Si alguna partición de la USB aparece montada en `MOUNTPOINTS`, desmonta cada una:

```bash
sudo umount /dev/PARTICION_USB
```

Sustituye `PARTICION_USB` por el nombre de la partición que identificaste. Repite el comando para las demás particiones montadas de esa memoria.

## 3. Escribe la ISO

Comprueba la ruta del archivo ISO y vuelve a verificar con `lsblk` que `DISPOSITIVO_USB` sea la memoria correcta. Luego ejecuta:

```bash
sudo dd if="RUTA_DE_LA_ISO" of="/dev/DISPOSITIVO_USB" bs=4M status=progress conv=fsync
```

Reemplaza `RUTA_DE_LA_ISO` por la ruta del archivo ISO y `DISPOSITIVO_USB` por el dispositivo completo de la memoria. Revisa con cuidado el valor de `of=`: es el destino que se sobrescribirá.

Espera a que `dd` termine y vuelva a aparecer el indicador de la terminal. Después ejecuta:

```bash
sync
```

Ya puedes retirar la memoria y arrancar el ordenador desde ella. Este proceso crea un Live USB; los cambios realizados durante su uso no se guardan necesariamente.

Para conocer las opciones de `dd`, consulta el [manual de GNU Coreutils](https://www.gnu.org/software/coreutils/manual/coreutils.html#dd-invocation). La opción `status=progress` muestra el avance y `conv=fsync` espera a que se escriban los datos antes de terminar.
