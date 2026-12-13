#!/usr/bin/env bash
# Usage: ./build.sh TARGET
#   wk42  (sekigon dial + PAW3222): DT (dongle with 1.14" screen) | D (dongle, no screen) | L | R | LC (left as central, no dongle)
#   wk42b (MEH01 roller + PMW3610): bD (dongle) | bL | bR | bRC (right as central, no dongle)
# Uses the DYA (cormoran main+dya) west workspace in $WS and the modules in $MOD. Output: ./out/
set -e
cd "$(dirname "$0")"; mkdir -p out
WS="${WS:-$PWD/../ws}"; MOD="${MOD:-$PWD/../modules}"   # WS = west workspace of the DYA fork (see ../README.md)
XIAO="xiao_ble//zmk"; PROMICRO="nice_nano@2.0.0//zmk"; STUDIO="-S studio-rpc-usb-uart"
case "$1" in
  D)   B=$PROMICRO; SH=wk42_dongle;  SN=$STUDIO ;;
  DT|DTF) B=$PROMICRO; SH="dongle_screen wk42_tela114 wk42_dongle"; SN=$STUDIO; BN=wk42_dongle_tela
       [ "$1" = DTF ] && { CM="-DCONFIG_DONGLE_SCREEN_FLIPPED=y"; BN=wk42_dongle_tela_girada; } ;;
  L|R) B=$XIAO;     SH=wk42_$1;      SN="" ;;
  LC)  B=$XIAO;     SH=wk42_LC;      SN=$STUDIO ;;
  bD)  B=$PROMICRO; SH=wk42b_dongle; SN=$STUDIO ;;
  bL)  B=$XIAO;     SH=wk42b_L;      SN="" ;;
  bR)  B=$XIAO;     SH=wk42b_R;      SN="" ;;
  bRC) B=$XIAO;     SH=wk42b_RC;     SN=$STUDIO ;;
  *) echo "usage: $0 D|DT|DTF|L|LC|R|bD|bL|bR|bRC"; exit 1 ;;
esac
BN=${BN:-$SH}
ROOT="$(cd ../.. && pwd)"   # repo root = zephyr module (zephyr/module.yml)
podman run --rm -v "$WS":/ws -v "$ROOT":/repo -v "$MOD/zmk-driver-hires-dial":/m2 \
  -v "$MOD/zmk-driver-pmw3610":/m3 -v "$MOD/dongle-tela":/m4 -w /ws docker.io/zmkfirmware/zmk-build-arm:stable bash -c \
  "git config --global --add safe.directory '*'; west zephyr-export >/dev/null 2>&1; \
  west build -p -s zmk/app -d build/$BN -b '$B' $SN -- -DSHIELD='$SH' -DZMK_CONFIG=/repo/config -DZMK_EXTRA_MODULES='/repo;/m2;/m3;/m4' $CM 2>&1 | tail -${2:-40}"
cp "$WS/build/$BN/zephyr/zmk.uf2" "out/$BN.uf2" && ls -la "out/$BN.uf2"
