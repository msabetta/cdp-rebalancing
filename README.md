# cdp-rebalancing

Script bash per il riequilibrio dei dati su cluster Cloudera CDP (ambiente di collaudo).

## Contenuto

| File | Scopo |
|---|---|
| `scripts/check_cluster.sh` | Stato DataNode, `DFS Used%` e fsck |
| `scripts/rebalance_collaudo.sh` | Riequilibrio HDFS tra DataNode (`hdfs balancer`) |
| `scripts/diskbalance_node.sh` | Riequilibrio tra dischi dello stesso DataNode (`hdfs diskbalancer`, CDP 7.1+) |

## Variabili principali

- `THRESHOLD` soglia di sbilanciamento in % (default 10)
- `BANDWIDTH` banda del balancer in byte/s (default 100 MB/s)
- `HDFS_USER` utente che esegue i comandi (default `hdfs`)
- `LOG_DIR` directory dei log (default `/var/log/rebalance`)
- `DRY_RUN=1` esegue solo i controlli, senza avviare il riequilibrio
- `NAMENODE_URI` richiesta da `diskbalance_node.sh`, es. `hdfs://nn-host:8020`

## Uso

```bash
# Controllo stato
./scripts/check_cluster.sh

# Simulazione
DRY_RUN=1 ./scripts/rebalance_collaudo.sh

# Riequilibrio tra DataNode
THRESHOLD=5 ./scripts/rebalance_collaudo.sh

# Riequilibrio dei dischi di un nodo
NAMENODE_URI=hdfs://nn-host:8020 DRY_RUN=1 ./scripts/diskbalance_node.sh dn-host.example.com
```

## Note

- Lanciare dentro `tmux` o `screen`: il balancer può durare ore.
- Su cluster Kerberizzato vedi `docs/ticket-kerberos.md`.
- Testare sempre prima su collaudo.
