#!/usr/bin/env bash
# Documentación: [README.md](README.md) (en esta carpeta)
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
ZSHRC="$HOME/.zshrc"
P10K_CONFIG="$HOME/.p10k.zsh"
MARKER="# >>> configuración Linux del proyecto >>>"

if ! command -v kitty >/dev/null 2>&1; then
  printf 'Error: Kitty no está instalado o no está en PATH.\n' >&2
  exit 1
fi

if ! command -v zsh >/dev/null 2>&1; then
  printf 'Error: Zsh no está instalado o no está en PATH.\n' >&2
  exit 1
fi

mkdir -p "$CONFIG_DIR"
cp -a "$SCRIPT_DIR/kitty" "$CONFIG_DIR/"
cp "$SCRIPT_DIR/zsh-config/.p10k.zsh" "$P10K_CONFIG"

if ! grep -Fq "$MARKER" "$ZSHRC" 2>/dev/null; then
  {
    printf '\n%s\n' "$MARKER"
    cat "$SCRIPT_DIR/zsh-config/zsh-config.txt"
    printf '\n# <<< configuración Linux del proyecto <<<\n'
  } >> "$ZSHRC"
fi

printf 'Configuración de Kitty y Zsh copiada. Abre una nueva terminal Zsh para cargar los cambios.\n'
