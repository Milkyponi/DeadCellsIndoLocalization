#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PATCH_DIR="$SCRIPT_DIR/patch_data"
PY_SCRIPT="$SCRIPT_DIR/patch_res_pak.py"

echo "=============================================================="
echo "  DEAD CELLS - LOKALISASI BAHASA INDONESIA (v1.0.0)"
echo "  Base Game + Full DLC (English UI / Indonesian Dialogue)"
echo "=============================================================="
echo ""

if ! command -v python3 >/dev/null 2>&1; then
  echo "[ERROR] python3 tidak ditemukan. Pasang python3 terlebih dahulu."
  exit 1
fi

GAME_DIR=""
CANDIDATES=(
  "$SCRIPT_DIR"
  "$HOME/.local/share/Steam/steamapps/common/Dead Cells"
  "$HOME/.steam/steam/steamapps/common/Dead Cells"
  "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/common/Dead Cells"
  "/run/media/mmcblk0p1/steamapps/common/Dead Cells"
)

for d in "${CANDIDATES[@]}"; do
  if [[ -f "$d/res.pak" ]]; then
    GAME_DIR="$d"
    break
  fi
done

while [[ -z "$GAME_DIR" || ! -f "$GAME_DIR/res.pak" ]]; do
  echo "Folder Dead Cells (berisi res.pak) tidak terdeteksi otomatis."
  read -r -p "Masukkan path lengkap folder Dead Cells: " GAME_DIR
  GAME_DIR="${GAME_DIR%\"}"
  GAME_DIR="${GAME_DIR#\"}"
  if [[ ! -f "$GAME_DIR/res.pak" ]]; then
    echo "[ERROR] res.pak tidak ditemukan di: $GAME_DIR"
    echo ""
  fi
done

echo "Folder game terdeteksi: $GAME_DIR"
echo ""
echo "Pilih aksi:"
echo "  [1] Pasang / Update Mod Bahasa Indonesia (otomatis backup res.pak.orig.bak)"
echo "  [2] Uninstall / Kembalikan ke Bahasa Inggris Original"
echo "  [3] Cek / Verifikasi Integritas res.pak"
echo "  [4] Keluar"
echo ""
read -r -p "Masukkan pilihan (1-4): " CHOICE

case "$CHOICE" in
  1)
    python3 "$PY_SCRIPT" install --game-dir "$GAME_DIR" --patch-dir "$PATCH_DIR"
    echo ""
    echo "SELESAI! Mod langsung aktif di slot bahasa English tanpa perlu ubah menu."
    ;;
  2)
    python3 "$PY_SCRIPT" uninstall --game-dir "$GAME_DIR"
    ;;
  3)
    python3 "$PY_SCRIPT" verify --game-dir "$GAME_DIR"
    ;;
  *)
    exit 0
    ;;
esac
