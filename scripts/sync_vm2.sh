#!/bin/bash
# Synchronisation VM1 (storage-primary) -> VM2 (storage-secondary)
# Lancé par Cron toutes les 2 minutes (voir config/crontab.example)
LOG=/home/ubuntu/sync.log
echo "[$(date '+%F %T')] Debut synchronisation" >> $LOG
rsync -av --exclude lost+found -e "ssh -i /home/ubuntu/.ssh/id_sync" /srv/storage/ ubuntu@172.31.50.18:/srv/storage/ >> $LOG 2>&1
RC=$?
echo "[$(date '+%F %T')] Fin synchronisation (code retour: $RC)" >> $LOG
