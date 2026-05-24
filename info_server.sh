#!/bin/bash
set -euo pipefail

NOMBREPROYECTO=$1

if [ -z "$NOMBREPROYECTO" ]; then
	echo "Error: debe especificar el nombre"
	exit 1
fi

echo "Nombre del proyecto: $NOMBREPROYECTO"
echo "Fecha: $(date)"
echo ""
echo "USO DE DISCO:"
df -h | grep -v tmpfs

# Memoria RAM
echo ""
echo "MEMORIA RAM:"
free -h

echo "------------------------------------"
exit 0
