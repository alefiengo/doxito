#!/bin/sh
set -eu
umask 077
# The first non-empty locale wins, even for C or POSIX.
locale=${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}
case $locale in [eE][sS]*) language=es ;; *) language=en ;; esac
message() {
  if [ "$language" = es ]; then printf '%s\n' "$1"; else printf '%s\n' "$2"; fi
}
fail() { echo "doxito: $1" >&2; exit 1; }
# doxito update refuses root, so a root install could not update itself.
if [ "$(id -u)" = 0 ] && [ "${DOXITO_ALLOW_ROOT:-}" != 1 ]; then
  fail "$(message 'Ejecuta el instalador desde tu cuenta de usuario, sin privilegios de administrador. Para instalar como root, define DOXITO_ALLOW_ROOT=1.' 'Run the installer from your user account without administrator privileges. To install as root, set DOXITO_ALLOW_ROOT=1.')"
fi
case $(uname -s) in
  Linux) platform=linux ;;
  Darwin) platform=darwin ;;
  *) fail "$(message 'Sistema operativo no compatible.' 'Unsupported operating system.')" ;;
esac
case $(uname -m) in
  x86_64|amd64) arch=amd64 ;;
  aarch64|arm64) arch=arm64 ;;
  *) fail "$(message 'Arquitectura no compatible.' 'Unsupported architecture.')" ;;
esac

asset=doxito-$platform-$arch
base=${DOXITO_INSTALL_BASE_URL:-https://github.com/alefiengo/doxito/releases}
version=${DOXITO_VERSION:-latest}
case $version in
  latest) url=${base%/}/latest/download ;;
  *[!A-Za-z0-9._+-]*|.|..) fail "$(message 'Versión no válida.' 'Invalid version.')" ;;
  *) url=${base%/}/download/$version ;;
esac
# Same rules as install.ps1 and doxito update: no credentials in the URL, and
# plain HTTP only for localhost, [::1] or a 127.x.y.z address.
is_loopback() {
  case $1 in localhost|'[::1]') return 0 ;; 127.*) ;; *) return 1 ;; esac
  case $1 in *[!0-9.]*|*.|*..*) return 1 ;; esac
  saved_ifs=$IFS
  IFS=.
  set -- $1
  IFS=$saved_ifs
  [ $# -eq 4 ] || return 1
  for octet do
    case $octet in ''|0?*|????*) return 1 ;; esac
    [ "$octet" -le 255 ] || return 1
  done
}
case $base in
  https://*|http://*) authority=${base#*://}; authority=${authority%%/*} ;;
  *) fail "$(message 'La descarga requiere HTTPS o un servidor local.' 'Downloads require HTTPS or a local server.')" ;;
esac
case $authority in
  *@*) fail "$(message 'La URL de descarga no debe incluir credenciales ni el carácter @.' 'The download URL must not include credentials or the @ character.')" ;;
esac
case $base in
  https://*) protocols='=https' ;;
  *)
    host=$authority
    case $authority in
      '[::1]'*) host='[::1]' ;;
      *:*) host=${authority%%:*} ;;
    esac
    port=${authority#"$host"}
    case $port in
      ''|:*) ;;
      *) fail "$(message 'La descarga requiere HTTPS o un servidor local.' 'Downloads require HTTPS or a local server.')" ;;
    esac
    is_loopback "$host" || fail "$(message 'La descarga requiere HTTPS o un servidor local.' 'Downloads require HTTPS or a local server.')"
    case $port in :|:*[!0-9]*) fail "$(message 'Puerto local no válido.' 'Invalid local port.')" ;; esac
    protocols='=http,https' ;;
esac

dir=$HOME/.local/bin
mkdir -p "$dir"
tmp=$(mktemp -d "$dir/.doxito-install.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
download() {
  curl --fail --silent --show-error --location --proto "$protocols" --proto-redir '=https' --connect-timeout 30 --speed-limit 1024 --speed-time 60 --max-time 900 --max-filesize "$2" --output "$tmp/$1" "$url/$1"
}
download checksums.txt 1048576
download "$asset" 268435456
expected=$(awk -v asset="$asset" 'NF==2 && ($2==asset || $2=="*" asset) {print tolower($1)}' "$tmp/checksums.txt")
if command -v sha256sum >/dev/null 2>&1; then
  actual=$(sha256sum < "$tmp/$asset")
else
  actual=$(shasum -a 256 < "$tmp/$asset")
fi
[ -s "$tmp/$asset" ] && [ "$expected" = "${actual%% *}" ] || fail "$(message 'Falló la verificación SHA-256.' 'SHA-256 verification failed.')"
chmod 755 "$tmp/$asset"
[ ! -d "$dir/doxito" ] || fail "$(message 'El destino es un directorio.' 'The destination is a directory.')"
mv -f "$tmp/$asset" "$dir/doxito"
message 'Doxito se instaló en ~/.local/bin/doxito.' 'Doxito was installed at ~/.local/bin/doxito.'
case ":$PATH:" in *":$dir:"*) ;; *) message 'Añade ~/.local/bin a PATH para ejecutar doxito.' 'Add ~/.local/bin to PATH to run doxito.' >&2 ;; esac
