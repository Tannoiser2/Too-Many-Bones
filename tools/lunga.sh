#!/bin/bash
# Partita intera con l'interfaccia, senza schermo: tools/lunga.sh seme=1 eroi=.. posti=.. [altro]
cd "$(dirname "$0")/.."
timeout ${TEMPO:-300} ${GODOT:-godot} --headless --path . --audio-driver Dummy -- prova=partita foto=/tmp/niente.png vel=1000 voce=1 "$@" 2>&1 | grep -v -E "^$|Godot Engine|still in use|cleanup|resource.cpp|ObjectDB|WARN"
