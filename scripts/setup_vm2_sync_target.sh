#!/bin/bash
# VM2 : préparer la réception de la synchronisation (rsync + droits)
# Usage : sudo ./setup_vm2_sync_target.sh
set -e
getent group storage_users >/dev/null || groupadd -g 2000 storage_users
usermod -aG storage_users ubuntu
chown ubuntu:storage_users /srv/storage
chmod 2770 /srv/storage
apt install -y rsync
ls -ld /srv/storage
# Ensuite, ajouter la clé PUBLIQUE de VM1 dans ~/.ssh/authorized_keys :
#   mkdir -p ~/.ssh && chmod 700 ~/.ssh
#   echo "<contenu de id_sync.pub>" >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys
