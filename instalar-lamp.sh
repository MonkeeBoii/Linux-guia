#!/usr/bin/env bash
set -Eeuo pipefail

# Instala Apache, MySQL y PHP en Ubuntu Server.
# Ejecuta: chmod +x instalar-lamp.sh && ./instalar-lamp.sh
# Documentación: [docs/instalar-lamp.md](docs/instalar-lamp.md)

if [[ "${EUID}" -eq 0 ]]; then
  SUDO=()
elif command -v sudo >/dev/null 2>&1; then
  SUDO=(sudo)
else
  echo "Error: ejecuta como root o instala sudo para continuar." >&2
  exit 1
fi

if [[ ! -r /etc/os-release ]]; then
  echo "Error: no se pudo identificar el sistema operativo." >&2
  exit 1
fi

# shellcheck disable=SC1091
source /etc/os-release
if [[ "${ID:-}" != "ubuntu" ]]; then
  echo "Error: este script está preparado para Ubuntu Server." >&2
  exit 1
fi

echo "Actualizando la lista de paquetes..."
"${SUDO[@]}" apt update

echo "Instalando Apache, MySQL y PHP..."
"${SUDO[@]}" env DEBIAN_FRONTEND=noninteractive apt install -y \
  apache2 \
  mysql-server \
  php \
  libapache2-mod-php \
  php-mysql

echo "Habilitando e iniciando los servicios..."
"${SUDO[@]}" systemctl enable --now apache2
"${SUDO[@]}" systemctl enable --now mysql

echo
echo "Instalación terminada. Versiones instaladas:"
apache2 -v | head -n 1
php --version | head -n 1
mysql --version
echo
echo "Apache sirve archivos desde /var/www/html."
echo "Puedes comprobarlo desde el servidor con: curl http://localhost"
