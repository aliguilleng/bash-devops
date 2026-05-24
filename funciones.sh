#!/bin/bash
set -euo pipefail

# ── DEFINIR función ──
# Siempre definir ANTES de llamarla
saludar() {
    echo "Hola desde una función"
}

# ── Función con argumentos ──
# Los argumentos son $1 $2... DENTRO de la función
mostrar_info() {
    local nombre=$1        # 'local' = solo existe dentro de la función
    local version=$2
    echo "Proyecto: $nombre — Versión: $version"
}

# ── Función que retorna un valor ──
# En bash no se retornan strings, se usan de otra forma
obtener_fecha() {
    echo "$(date +%Y-%m-%d)"    # el echo es el "return"
}

# ── Llamar las funciones ──
saludar

mostrar_info "mi-app" "2.1.0"

FECHA=$(obtener_fecha)           # capturar el "return"
echo "Fecha capturada: $FECHA"
