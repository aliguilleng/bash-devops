#!/bin/bash
set -euo pipefail

# ── WHILE básico ──
CONTADOR=1
while [ $CONTADOR -le 5 ]; do
    echo "Vuelta número: $CONTADOR"
    ((CONTADOR++))
done

# ── WHILE leyendo un archivo línea por línea ──
# (MUY usado en DevOps — leer listas de servidores, IPs, etc.)
echo ""
echo "=== Leyendo archivo línea por línea ==="

# Primero creamos un archivo de prueba
cat > servidores.txt << EOF
web-01
web-02
db-01
cache-01
EOF

while IFS= read -r servidor; do
    echo "Procesando servidor: $servidor"
done < servidores.txt
