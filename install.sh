#!/usr/bin/env bash
set -euo pipefail

REPO="AlPeFe/kiku-remote"
BIN_DIR="${HOME}/.local/bin"
APP_DIR="${HOME}/.local/share/applications"
ICON_DIR="${HOME}/.local/share/icons/hicolor/256x256/apps"
BIN_PATH="${BIN_DIR}/kiku-remote"
DESKTOP_PATH="${APP_DIR}/kiku-remote.desktop"
ICON_PATH="${ICON_DIR}/kiku-remote.png"

if [ "${1:-}" = "--uninstall" ]; then
  rm -f "$BIN_PATH" "$DESKTOP_PATH" "$ICON_PATH"
  command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APP_DIR" >/dev/null 2>&1 || true
  echo "kiku-remote desinstalado."
  exit 0
fi

ARCH="$(uname -m)"
if [ "$ARCH" != "x86_64" ]; then
  echo "Solo hay binario precompilado para x86_64 (detectado: $ARCH). Compila con 'cd rust && cargo build --release' o usa remote.py." >&2
  exit 1
fi

mkdir -p "$BIN_DIR" "$APP_DIR" "$ICON_DIR"

echo "Descargando última release de ${REPO}..."
curl -fsSL "https://github.com/${REPO}/releases/latest/download/kiku-remote-linux-x86_64" -o "${BIN_PATH}.tmp"
chmod +x "${BIN_PATH}.tmp"
mv "${BIN_PATH}.tmp" "$BIN_PATH"

curl -fsSL "https://raw.githubusercontent.com/${REPO}/main/rust/icons/icon.png" -o "$ICON_PATH"

cat > "$DESKTOP_PATH" <<EOF
[Desktop Entry]
Type=Application
Name=kiku
Comment=Mando de escritorio LAN para kiku
Exec=${BIN_PATH}
Icon=kiku-remote
Terminal=false
Categories=Audio;Music;Player;
StartupWMClass=kiku-remote
EOF

command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APP_DIR" >/dev/null 2>&1 || true

echo "Instalado en ${BIN_PATH}"
echo "Acceso directo creado en ${DESKTOP_PATH}"

if command -v pacman >/dev/null 2>&1; then
  MISSING=()
  for pkg in webkit2gtk-4.1 gtk3 libayatana-appindicator; do
    pacman -Qi "$pkg" >/dev/null 2>&1 || MISSING+=("$pkg")
  done
  if [ ${#MISSING[@]} -gt 0 ]; then
    echo "Dependencias faltantes en Arch: sudo pacman -S --needed ${MISSING[*]}"
  fi
fi

case ":${PATH}:" in
  *":${BIN_DIR}:"*) ;;
  *) echo "Nota: añade ${BIN_DIR} a tu PATH para lanzarlo desde terminal como 'kiku-remote'." ;;
esac
