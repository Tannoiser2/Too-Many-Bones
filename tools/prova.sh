#!/bin/bash
# come foto.sh ma mostra tutto quello che stampa la prova
RIGHE=60 
cd "$(dirname "$0")/.."
P=$1; F=$2; shift 2
timeout ${TEMPO:-60} xvfb-run -a -s "-screen 0 1600x900x24" ${GODOT:-godot} --path . --audio-driver Dummy --rendering-driver opengl3 --resolution 1600x900 -- prova=$P foto=$F "$@" 2>&1 | grep -v -E "V-Sync|set_use_vsync|^$|OpenGL|Godot Engine" | head -$RIGHE
