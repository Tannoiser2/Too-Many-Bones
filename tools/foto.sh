#!/bin/bash
# Fotografie dell'interfaccia: tools/foto.sh <prova> <larghezza>x<altezza> <file.png> [altri parametri]
cd "$(dirname "$0")/.."
if ! grep -q x <(timeout 40 ${GODOT:-godot} --headless --path . --check-only -s scripts/main.gd 2>&1 | grep -q "SCRIPT ERROR" || echo x); then echo "NON COMPILA"; timeout 40 ${GODOT:-godot} --headless --path . --check-only -s scripts/main.gd 2>&1 | grep -A1 "SCRIPT ERROR" | head -8; exit 1; fi
P=$1; DIM=$2; F=$(realpath -m $3); shift 3
timeout ${TEMPO:-60} xvfb-run -a -s "-screen 0 ${DIM}x24" ${GODOT:-godot} --path . --audio-driver Dummy --rendering-driver opengl3 --resolution $DIM -- prova=$P foto=$F "$@" 2>&1 | grep -E -A2 "SCRIPT ERROR" | head -${RIGHE:-20}
