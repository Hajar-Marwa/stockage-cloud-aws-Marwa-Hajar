#!/bin/bash
# VM3 : constat de la panne puis bascule manuelle vers VM2
# Usage : sudo ./failover_vm3.sh 172.31.50.18      (IP privée du serveur de secours)
BACKUP_IP=${1:?Usage: $0 <IP_privee_serveur_secours>}
echo "[$(date '+%F %T')] Test d'écriture sur le partage principal"
timeout 15 touch /mnt/shared/.test_ecriture; RC=$?
echo "Code retour: $RC (124 = délai dépassé : serveur principal indisponible)"
echo "[$(date '+%F %T')] Début de la bascule"
umount -f -l /mnt/shared
mount -t nfs ${BACKUP_IP}:/srv/storage /mnt/shared
echo "[$(date '+%F %T')] Bascule terminée"
mount | grep shared
ls -l /mnt/shared
