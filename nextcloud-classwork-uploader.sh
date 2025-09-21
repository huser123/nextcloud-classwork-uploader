#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
export LANG=C

##### KONFIG #####
NC_USER="NC_USER"
NC_PASS="NC_PASS"
BASE_URL="https://NC_URL/remote.php/dav/files/${NC_USER}/vizsga_beadasok"
##################

# Függőségek
for c in curl tar sed; do command -v "$c" >/dev/null || { echo "❌ Hiányzó parancs: $c" >&2; exit 3; }; done

# --- Stabil magyar ékezet eltávolítás (egyenkénti csere) ---
normalize() {
  local s
  s="$(printf '%s' "$1" \
    | sed -e 's/á/a/g' -e 's/Á/A/g' \
          -e 's/é/e/g' -e 's/É/E/g' \
          -e 's/í/i/g' -e 's/Í/I/g' \
          -e 's/ó/o/g' -e 's/Ó/O/g' \
          -e 's/ö/o/g' -e 's/Ö/O/g' \
          -e 's/ő/o/g' -e 's/Ő/O/g' \
          -e 's/ú/u/g' -e 's/Ú/U/g' \
          -e 's/ü/u/g' -e 's/Ü/U/g' \
          -e 's/ű/u/g' -e 's/Ű/U/g' )"
  printf '%s' "$s" | sed -E 's/[^A-Za-z0-9]+/_/g; s/_+/_/g; s/^_+|_+$//g'
}

# --- Bemenet ---
read -rp "Diák neve: " DIAK_NEV_RAW
read -rp "Osztály (pl. 13A): " OSZTALY_RAW

DIAK_NEV="$(normalize "$DIAK_NEV_RAW")"
OSZTALY="$(normalize "$OSZTALY_RAW")"
[ -n "$DIAK_NEV" ] && [ -n "$OSZTALY" ] || { echo "❌ Érvénytelen név vagy osztály." >&2; exit 4; }

CIMKE="${OSZTALY}_${DIAK_NEV}"
TS="$(date +%Y%m%d_%H%M%S)"   # időbélyeg

# --- Csomagolás (a script könyvtára) ---
SCRIPT_PATH="$(readlink -f "$0")"
SCRIPT_DIR="$(dirname "$SCRIPT_PATH")"
ARCHIVE="/tmp/${CIMKE}_${TS}.tar.gz"
trap 'rm -f "$ARCHIVE"' EXIT

tar -C "$SCRIPT_DIR" --transform "s,^,${CIMKE}/," -czf "$ARCHIVE" .
echo "📦 Csomag kész: $ARCHIVE"

# --- Mappák létrehozása + feltöltés ---
curl -s -u "${NC_USER}:${NC_PASS}" -X MKCOL "${BASE_URL}" >/dev/null || true
curl -s -u "${NC_USER}:${NC_PASS}" -X MKCOL "${BASE_URL}/${OSZTALY}" >/dev/null || true

DEST="${BASE_URL}/${OSZTALY}/${CIMKE}_${TS}.tar.gz"   # <--- most időbélyeges fájlnév kerül fel
curl -f -u "${NC_USER}:${NC_PASS}" -T "$ARCHIVE" "$DEST"
echo "✅ Feltöltve: ${DEST}"
