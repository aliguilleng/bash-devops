#!/bin/bash

# Script de chequeo del sistema
# Útil en cualquier servidor Linux

echo "=============================="
echo "  REPORTE DEL SISTEMA"
echo "  $(date)"
echo "=============================="

# Uso de disco
echo ""
echo "USO DE DISCO:"
df -h | grep -v tmpfs

# Memoria RAM
echo ""
echo "MEMORIA RAM:"
free -h

# Procesos que más consumen CPU
echo ""
echo "TOP 5 PROCESOS POR CPU:"
ps aux --sort=-%cpu | head -6

# Últimos 5 errores del sistema
echo ""
echo "LTIMOS ERRORES:"
journalctl -p err --since "1 hour ago" --no-pager 2>/dev/null | tail -5 \
    || echo "No se pudo leer journalctl"

echo ""
echo "=============================="
echo "  FIN DEL REPORTE"
echo "=============================="
