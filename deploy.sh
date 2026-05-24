#!/bin/bash
set -euo pipefail

# ── Variables globales ──
PROYECTO=$1
AMBIENTE=${2:-desarrollo}        # si no pasan $2, default = "desarrollo"
FECHA=$(date +%Y-%m-%d_%H-%M-%S)
LOG="deploy_$FECHA.log"

# ── Funciones ──
log() {
    echo "[$(date '+%H:%M:%S')] $*" | tee -a "$LOG"
}

validar_argumentos() {
    if [ -z "$PROYECTO" ]; then
        echo "Uso: ./deploy.sh <proyecto> [desarrollo|produccion]"
        exit 1
    fi
}

verificar_ambiente() {
    local amb=$1
    if [ "$amb" != "desarrollo" ] && [ "$amb" != "produccion" ]; then
        log "ERROR: Ambiente inválido: $amb"
        exit 1
    fi
}

hacer_backup() {
    local proyecto=$1
    log "Haciendo backup de $proyecto..."
    # Aquí iría el backup real — por ahora simulamos
    sleep 1
    log "Backup completado"
}

desplegar() {
    local proyecto=$1
    local ambiente=$2
    log "Desplegando $proyecto en $ambiente..."
    sleep 1
    log "Deploy completado"
}

validar_directorio(){
    BASE="/tmp"
    RUTA="${BASE}/${PROYECTO}"
    if [ ! -d "$RUTA" ]; then
        echo "Creando directorio..."
        mkdir -p "$RUTA"
    fi
}

notificar(){
    local resultado=$1      # recibe el código de salida
    local proyecto=$2

    if [ "$resultado" -eq 0 ]; then
        log "Deploy de $proyecto EXITOSO"
    else
        log "Deploy de $proyecto FALLÓ (código: $resultado)"
        exit 1
    fi
}

contar_logs() {
    local total
    total=$(ls *.log 2>/dev/null | wc -l)
    log "Archivos de log en esta carpeta: $total"
}

# ── Flujo principal ──
validar_argumentos
verificar_ambiente "$AMBIENTE"

log "=== INICIO DE DEPLOY ==="
log "Proyecto:  $PROYECTO"
log "Ambiente:  $AMBIENTE"

hacer_backup "$PROYECTO"

validar_directorio

desplegar "$PROYECTO" "$AMBIENTE"

notificar $? "$PROYECTO"

contar_logs

log "=== DEPLOY EXITOSO ==="
log "Log guardado en: $LOG"

exit 0
