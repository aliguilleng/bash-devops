#!/bin/bash
set -euo pipefail

# ── Entorno explícito para Cron ──
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
export HOME="/home/$(whoami)"
# ══════════════════════════════════════════
#  BACKUP DE MYSQL
#  Uso: ./backup_mysql.sh <base_de_datos>
#  Uso: ./backup_mysql.sh all   (todas las DBs)
# ══════════════════════════════════════════

# ── Configuración — ajusta estos valores ──
DB_USER="root"
DB_PASS=""                          # vacío si usas auth socket
DB_HOST="localhost"
BACKUP_DIR="$HOME/backups/mysql"
RETENTION_DIAS=7                    # borrar backups de más de 7 días
FECHA=$(date +%Y-%m-%d_%H-%M-%S)
TEMP_DIR=$(mktemp -d)
EXITOSO=false

# ── Colores para output ──
VERDE='\033[0;32m'
ROJO='\033[0;31m'
AMARILLO='\033[1;33m'
NC='\033[0m'                        # sin color

# ── Funciones ──
log() {
    echo -e "[$(date '+%H:%M:%S')] $*"
}

ok()    { log "${VERDE}✅ $*${NC}"; }
error() { log "${ROJO}❌ $*${NC}"; }
warn()  { log "${AMARILLO}⚠️  $*${NC}"; }

limpiar() {
    local codigo=$?
    rm -rf "$TEMP_DIR"

    if [ "$EXITOSO" = true ]; then
        ok "Backup completado exitosamente"
    else
        error "Backup falló con código: $codigo"
    fi
}

trap limpiar EXIT

validar_argumentos() {
    if [ -z "${1:-}" ]; then
        echo "Uso: ./backup_mysql.sh <nombre_db>"
        echo "     ./backup_mysql.sh all"
        exit 2
    fi
}

verificar_mysql() {
    log "Verificando conexión a MySQL..."
    if ! mysqladmin ping -h"$DB_HOST" -u"$DB_USER" \
        ${DB_PASS:+-p"$DB_PASS"} --silent 2>/dev/null; then
        error "No se puede conectar a MySQL en $DB_HOST"
        exit 1
    fi
    ok "Conexión a MySQL OK"
}

crear_directorio_backup() {
    mkdir -p "$BACKUP_DIR"
    ok "Directorio de backup: $BACKUP_DIR"
}

hacer_backup_db() {
    local db=$1
    local archivo="$BACKUP_DIR/${db}_${FECHA}.sql.gz"

    log "Haciendo backup de: $db"

    mysqldump \
        -h"$DB_HOST" \
        -u"$DB_USER" \
        ${DB_PASS:+-p"$DB_PASS"} \
        --single-transaction \
        --routines \
        --triggers \
        "$db" | gzip > "$archivo"

    local tamanio
    tamanio=$(du -sh "$archivo" | cut -f1)
    ok "Backup creado: $(basename $archivo) ($tamanio)"
}

hacer_backup_todo() {
    log "Obteniendo lista de bases de datos..."

    local dbs
    dbs=$(mysql -h"$DB_HOST" -u"$DB_USER" \
        ${DB_PASS:+-p"$DB_PASS"} \
        -e "SHOW DATABASES;" 2>/dev/null \
        | grep -Ev "^(Database|information_schema|performance_schema|sys|mysql)$")

    if [ -z "$dbs" ]; then
        warn "No se encontraron bases de datos de usuario"
        return
    fi

    while IFS= read -r db; do
        hacer_backup_db "$db"
    done <<< "$dbs"
}

limpiar_backups_viejos() {
    log "Buscando backups de más de $RETENTION_DIAS días..."
    local count
    count=$(find "$BACKUP_DIR" -name "*.sql.gz" \
        -mtime +$RETENTION_DIAS | wc -l)

    if [ "$count" -gt 0 ]; then
        find "$BACKUP_DIR" -name "*.sql.gz" \
            -mtime +$RETENTION_DIAS -delete
        ok "Eliminados $count backups antiguos"
    else
        log "No hay backups antiguos para eliminar"
    fi
}

mostrar_resumen() {
    echo ""
    echo "══════════════════════════════════"
    log "RESUMEN DE BACKUPS:"
    ls -lh "$BACKUP_DIR"/*.sql.gz 2>/dev/null \
        | awk '{print "  "$NF" ("$5")"}' \
        || warn "No hay backups en $BACKUP_DIR"
    echo "══════════════════════════════════"
}

notificar() {
    local exitoso=$1
    local db=$2
    local mensaje

    if [ "$exitoso" = true ]; then
        mensaje="✅ Backup de $db completado — $(date)"
    else
        mensaje="❌ Backup de $db FALLÓ — $(date) — revisa $LOG"
    fi

    # Por ahora solo log — luego conectamos email o Slack
    log "$mensaje"

    # Guardar también en log permanente
    echo "$mensaje" >> "$HOME/logs/backup-historial.log"
}

# ── Flujo principal ──
TARGET=${1:-}

validar_argumentos "$TARGET"

log "=== INICIO DE BACKUP MYSQL ==="
log "Target: $TARGET"

verificar_mysql
crear_directorio_backup

if [ "$TARGET" = "all" ]; then
    hacer_backup_todo
else
    hacer_backup_db "$TARGET"
fi

limpiar_backups_viejos
mostrar_resumen

EXITOSO=true
exit 0
