#!/bin/bash
set -euo pipefail

# ── FOR clásico ──
echo "=== Contando ==="
for i in 1 2 3 4 5; do
    echo "Número: $i"
done

# ── FOR con rango ──
echo ""
echo "=== Rango ==="
for i in {1..5}; do
    echo "Item: $i"
done

# ── FOR sobre archivos ── (esto lo usarás mucho en DevOps)
echo ""
echo "=== Archivos .sh en esta carpeta ==="
for archivo in *.sh; do
    echo "Encontré: $archivo"
done

# ── FOR sobre la salida de un comando ──
echo ""
echo "=== Usuarios del sistema ==="
for usuario in $(cut -d: -f1 /etc/passwd | head -5); do
    echo "Usuario: $usuario"
done
