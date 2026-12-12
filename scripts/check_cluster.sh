#!/usr/bin/env bash
# check_cluster.sh
# Stato rapido del cluster prima di un rebalancing: DataNode, DFS Used%, fsck.
set -euo pipefail

HDFS_USER="${HDFS_USER:-hdfs}"

echo "== DataNode e utilizzo =="
sudo -u "$HDFS_USER" hdfs dfsadmin -report | grep -E '^(Name|DFS Used%|Decommission Status)'

echo
echo "== fsck (ultime righe) =="
sudo -u "$HDFS_USER" hdfs fsck / | tail -n 15
