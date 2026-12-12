#!/usr/bin/env bash
# diskbalance_node.sh
# Riequilibrio tra dischi dello stesso DataNode tramite HDFS Disk Balancer (CDP 7.1+)
set -euo pipefail

NAMENODE_URI="${NAMENODE_URI:?impostare NAMENODE_URI, es. hdfs://nn-host:8020}"
DATANODE="${1:?uso: $0 <datanode-hostname>}"
HDFS_USER="${HDFS_USER:-hdfs}"
LOG_DIR="${LOG_DIR:-/var/log/rebalance}"
DRY_RUN="${DRY_RUN:-0}"

TS="$(date +%Y%m%d_%H%M%S)"
LOG_FILE="${LOG_DIR}/diskbalance_${DATANODE}_${TS}.log"
PLAN_FILE="${LOG_DIR}/plan_${DATANODE}_${TS}.json"

log() { echo "[$(date '+%F %T')] $*" | tee -a "$LOG_FILE"; }
die() { log "ERRORE: $*"; exit 1; }

mkdir -p "$LOG_DIR" || die "impossibile creare $LOG_DIR"
command -v hdfs >/dev/null || die "comando hdfs non trovato"

log "Generazione piano per $DATANODE"
sudo -u "$HDFS_USER" hdfs diskbalancer -uri "$NAMENODE_URI" -plan "$DATANODE" -out "$PLAN_FILE" >> "$LOG_FILE" 2>&1 \
    || die "generazione piano fallita"
log "Piano salvato in $PLAN_FILE"

if [[ "$DRY_RUN" == "1" ]]; then
    log "DRY_RUN attivo: piano generato ma non eseguito"
    exit 0
fi

log "Esecuzione piano"
sudo -u "$HDFS_USER" hdfs diskbalancer -uri "$NAMENODE_URI" -execute "$PLAN_FILE" >> "$LOG_FILE" 2>&1 \
    || die "esecuzione piano fallita"

log "Stato del riequilibrio"
sudo -u "$HDFS_USER" hdfs diskbalancer -uri "$NAMENODE_URI" -query "$DATANODE" >> "$LOG_FILE" 2>&1 || true
log "Completato. Log: $LOG_FILE"
