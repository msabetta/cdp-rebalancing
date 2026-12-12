#!/usr/bin/env bash
# rebalance_collaudo.sh
# Riequilibrio HDFS su cluster CDP di collaudo
set -euo pipefail

THRESHOLD="${THRESHOLD:-10}"                 # soglia % di sbilanciamento
BANDWIDTH="${BANDWIDTH:-104857600}"          # byte/s (default 100 MB/s)
HDFS_USER="${HDFS_USER:-hdfs}"
LOG_DIR="${LOG_DIR:-/var/log/rebalance}"
DRY_RUN="${DRY_RUN:-0}"

TS="$(date +%Y%m%d_%H%M%S)"
LOG_FILE="${LOG_DIR}/rebalance_${TS}.log"

log() { echo "[$(date '+%F %T')] $*" | tee -a "$LOG_FILE"; }
die() { log "ERRORE: $*"; exit 1; }

mkdir -p "$LOG_DIR" || die "impossibile creare $LOG_DIR"

# 1. Verifica che i comandi HDFS siano disponibili
command -v hdfs >/dev/null || die "comando hdfs non trovato"

# 2. Stato del cluster
log "Report DataNode"
REPORT="$(sudo -u "$HDFS_USER" hdfs dfsadmin -report 2>&1)" || die "dfsadmin -report fallito"
echo "$REPORT" >> "$LOG_FILE"

LIVE_NODES=$(echo "$REPORT" | grep -c '^Name:' || true)
log "DataNode attivi: $LIVE_NODES"

# 3. Controllo salute filesystem
log "fsck su /"
FSCK_OUT="$(sudo -u "$HDFS_USER" hdfs fsck / 2>&1 | tail -n 20)"
echo "$FSCK_OUT" >> "$LOG_FILE"
if ! echo "$FSCK_OUT" | grep -q "is HEALTHY"; then
    die "fsck non HEALTHY: controlla $LOG_FILE prima di procedere"
fi
log "fsck HEALTHY"

# 4. Banda del balancer
log "Imposto banda balancer a ${BANDWIDTH} byte/s"
sudo -u "$HDFS_USER" hdfs dfsadmin -setBalancerBandwidth "$BANDWIDTH" >> "$LOG_FILE" 2>&1

# 5. Lancio balancer
if [[ "$DRY_RUN" == "1" ]]; then
    log "DRY_RUN attivo: il balancer non viene lanciato"
    exit 0
fi

log "Avvio balancer (threshold=${THRESHOLD})"
if sudo -u "$HDFS_USER" hdfs balancer -threshold "$THRESHOLD" >> "$LOG_FILE" 2>&1; then
    log "Balancer completato"
else
    die "balancer terminato con errore"
fi

# 6. Report finale
log "Report finale"
sudo -u "$HDFS_USER" hdfs dfsadmin -report 2>&1 | grep -E '^(Name|DFS Used%)' >> "$LOG_FILE"
log "Log salvato in $LOG_FILE"
